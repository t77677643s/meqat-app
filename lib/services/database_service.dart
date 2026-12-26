import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/deduction.dart';
import '../models/work_log.dart';
import '../models/worker.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  static const _dbName = 'meqat_workforce.db';
  static const _dbVersion = 1;

  Database? _db;

  Future<Database> get database async {
    final existing = _db;
    if (existing != null && existing.isOpen) return existing;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, _dbName);
    return openDatabase(
      dbPath,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE workers (
            id TEXT PRIMARY KEY,
            owner_id TEXT NOT NULL,
            name TEXT NOT NULL,
            phone TEXT,
            role TEXT,
            photo_path TEXT,
            hourly_rate REAL NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            sync_status INTEGER NOT NULL DEFAULT 1,
            is_deleted INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE work_logs (
            id TEXT PRIMARY KEY,
            owner_id TEXT NOT NULL,
            worker_id TEXT NOT NULL,
            work_date TEXT NOT NULL,
            start_datetime TEXT NOT NULL,
            end_datetime TEXT,
            start_period TEXT NOT NULL,
            end_period TEXT,
            location TEXT NOT NULL DEFAULT '',
            task_description TEXT NOT NULL DEFAULT '',
            notes TEXT,
            duration_minutes INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            sync_status INTEGER NOT NULL DEFAULT 1,
            is_deleted INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY (worker_id) REFERENCES workers (id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE deductions (
            id TEXT PRIMARY KEY,
            owner_id TEXT NOT NULL,
            worker_id TEXT NOT NULL,
            deduction_date TEXT NOT NULL,
            duration_minutes INTEGER NOT NULL,
            reason TEXT NOT NULL DEFAULT '',
            notes TEXT,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            sync_status INTEGER NOT NULL DEFAULT 1,
            is_deleted INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY (worker_id) REFERENCES workers (id) ON DELETE CASCADE
          )
        ''');

        await db.execute('CREATE INDEX idx_workers_owner ON workers(owner_id, is_deleted)');
        await db.execute('CREATE INDEX idx_logs_owner_worker ON work_logs(owner_id, worker_id, is_deleted)');
        await db.execute('CREATE INDEX idx_logs_date ON work_logs(work_date)');
        await db.execute('CREATE INDEX idx_deds_owner_worker ON deductions(owner_id, worker_id, is_deleted)');
        await db.execute('CREATE INDEX idx_deds_date ON deductions(deduction_date)');
      },
    );
  }

  // -------------------- Workers --------------------

  Future<List<Worker>> getWorkers(String ownerId, {bool includeDeleted = false}) async {
    final db = await database;
    final where = includeDeleted ? 'owner_id = ?' : 'owner_id = ? AND is_deleted = 0';
    final rows = await db.query(
      'workers',
      where: where,
      whereArgs: [ownerId],
      orderBy: 'created_at DESC',
    );
    return rows.map(Worker.fromMap).toList();
  }

  Future<Worker?> getWorkerById(String id) async {
    final db = await database;
    final rows = await db.query('workers', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return Worker.fromMap(rows.first);
  }

  Future<void> upsertWorker(Worker worker) async {
    final db = await database;
    await db.insert(
      'workers',
      worker.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> softDeleteWorker(String workerId) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    await db.transaction((txn) async {
      await txn.update(
        'workers',
        {'is_deleted': 1, 'updated_at': now, 'sync_status': 1},
        where: 'id = ?',
        whereArgs: [workerId],
      );
      await txn.update(
        'work_logs',
        {'is_deleted': 1, 'updated_at': now, 'sync_status': 1},
        where: 'worker_id = ?',
        whereArgs: [workerId],
      );
      await txn.update(
        'deductions',
        {'is_deleted': 1, 'updated_at': now, 'sync_status': 1},
        where: 'worker_id = ?',
        whereArgs: [workerId],
      );
    });
  }

  // -------------------- Work Logs --------------------

  Future<List<WorkLog>> getWorkLogs(String ownerId, {String? workerId, bool includeDeleted = false}) async {
    final db = await database;
    final clauses = <String>['owner_id = ?'];
    final args = <Object?>[ownerId];
    if (!includeDeleted) clauses.add('is_deleted = 0');
    if (workerId != null) {
      clauses.add('worker_id = ?');
      args.add(workerId);
    }
    final rows = await db.query(
      'work_logs',
      where: clauses.join(' AND '),
      whereArgs: args,
      orderBy: 'start_datetime DESC',
    );
    return rows.map(WorkLog.fromMap).toList();
  }

  Future<void> upsertWorkLog(WorkLog log) async {
    final db = await database;
    await db.insert(
      'work_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> softDeleteWorkLog(String logId) async {
    final db = await database;
    await db.update(
      'work_logs',
      {
        'is_deleted': 1,
        'updated_at': DateTime.now().toIso8601String(),
        'sync_status': 1,
      },
      where: 'id = ?',
      whereArgs: [logId],
    );
  }

  // -------------------- Deductions --------------------

  Future<List<Deduction>> getDeductions(String ownerId, {String? workerId, bool includeDeleted = false}) async {
    final db = await database;
    final clauses = <String>['owner_id = ?'];
    final args = <Object?>[ownerId];
    if (!includeDeleted) clauses.add('is_deleted = 0');
    if (workerId != null) {
      clauses.add('worker_id = ?');
      args.add(workerId);
    }
    final rows = await db.query(
      'deductions',
      where: clauses.join(' AND '),
      whereArgs: args,
      orderBy: 'deduction_date DESC, created_at DESC',
    );
    return rows.map(Deduction.fromMap).toList();
  }

  Future<void> upsertDeduction(Deduction deduction) async {
    final db = await database;
    await db.insert(
      'deductions',
      deduction.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> softDeleteDeduction(String deductionId) async {
    final db = await database;
    await db.update(
      'deductions',
      {
        'is_deleted': 1,
        'updated_at': DateTime.now().toIso8601String(),
        'sync_status': 1,
      },
      where: 'id = ?',
      whereArgs: [deductionId],
    );
  }

  // -------------------- Sync Helpers --------------------

  Future<int> countPendingSync(String ownerId) async {
    final db = await database;
    final w = Sqflite.firstIntValue(await db.rawQuery(
          'SELECT COUNT(*) FROM workers WHERE owner_id = ? AND sync_status = 1',
          [ownerId],
        )) ??
        0;
    final l = Sqflite.firstIntValue(await db.rawQuery(
          'SELECT COUNT(*) FROM work_logs WHERE owner_id = ? AND sync_status = 1',
          [ownerId],
        )) ??
        0;
    final d = Sqflite.firstIntValue(await db.rawQuery(
          'SELECT COUNT(*) FROM deductions WHERE owner_id = ? AND sync_status = 1',
          [ownerId],
        )) ??
        0;
    return w + l + d;
  }

  Future<List<Worker>> getPendingWorkers(String ownerId) async {
    final db = await database;
    final rows = await db.query(
      'workers',
      where: 'owner_id = ? AND sync_status = 1',
      whereArgs: [ownerId],
    );
    return rows.map(Worker.fromMap).toList();
  }

  Future<List<WorkLog>> getPendingWorkLogs(String ownerId) async {
    final db = await database;
    final rows = await db.query(
      'work_logs',
      where: 'owner_id = ? AND sync_status = 1',
      whereArgs: [ownerId],
    );
    return rows.map(WorkLog.fromMap).toList();
  }

  Future<List<Deduction>> getPendingDeductions(String ownerId) async {
    final db = await database;
    final rows = await db.query(
      'deductions',
      where: 'owner_id = ? AND sync_status = 1',
      whereArgs: [ownerId],
    );
    return rows.map(Deduction.fromMap).toList();
  }

  Future<void> markSynced(String table, String id) async {
    final db = await database;
    await db.update(table, {'sync_status': 0}, where: 'id = ?', whereArgs: [id]);
  }

  /// Transfers all local Guest records to a newly authenticated Google account UID.
  Future<int> reassignOwner(String fromOwnerId, String toOwnerId) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    return db.transaction((txn) async {
      final wc = await txn.update(
        'workers',
        {'owner_id': toOwnerId, 'updated_at': now, 'sync_status': 1},
        where: 'owner_id = ?',
        whereArgs: [fromOwnerId],
      );
      final lc = await txn.update(
        'work_logs',
        {'owner_id': toOwnerId, 'updated_at': now, 'sync_status': 1},
        where: 'owner_id = ?',
        whereArgs: [fromOwnerId],
      );
      final dc = await txn.update(
        'deductions',
        {'owner_id': toOwnerId, 'updated_at': now, 'sync_status': 1},
        where: 'owner_id = ?',
        whereArgs: [fromOwnerId],
      );
      return wc + lc + dc;
    });
  }

  Future<bool> hasLocalData(String ownerId) async {
    final db = await database;
    final count = Sqflite.firstIntValue(await db.rawQuery(
          'SELECT COUNT(*) FROM workers WHERE owner_id = ? AND is_deleted = 0',
          [ownerId],
        )) ??
        0;
    return count > 0;
  }

  // -------------------- Backup / Restore --------------------

  Future<Map<String, dynamic>> exportBackup(String ownerId) async {
    final workers = await getWorkers(ownerId, includeDeleted: false);
    final logs = await getWorkLogs(ownerId, includeDeleted: false);
    final deds = await getDeductions(ownerId, includeDeleted: false);
    return {
      'app': 'meqat',
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'workers': workers.map((w) => w.toCloudJson()).toList(),
      'workLogs': logs.map((l) => l.toCloudJson()).toList(),
      'deductions': deds.map((d) => d.toCloudJson()).toList(),
    };
  }

  Future<int> importBackup(Map<String, dynamic> data, String targetOwnerId) async {
    if (data['app'] != 'meqat') {
      throw const FormatException('Invalid Meqat backup file');
    }
    final db = await database;
    int imported = 0;

    final rawWorkers = (data['workers'] as List<dynamic>?) ?? const [];
    final rawLogs = (data['workLogs'] as List<dynamic>?) ?? const [];
    final rawDeds = (data['deductions'] as List<dynamic>?) ?? const [];

    await db.transaction((txn) async {
      for (final item in rawWorkers) {
        final m = Map<String, dynamic>.from(item as Map);
        m['ownerId'] = targetOwnerId;
        final w = Worker.fromCloudJson(m).copyWith(syncStatus: 1);
        await txn.insert('workers', w.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
        imported++;
      }
      for (final item in rawLogs) {
        final m = Map<String, dynamic>.from(item as Map);
        m['ownerId'] = targetOwnerId;
        final l = WorkLog.fromCloudJson(m).copyWith(syncStatus: 1);
        await txn.insert('work_logs', l.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
        imported++;
      }
      for (final item in rawDeds) {
        final m = Map<String, dynamic>.from(item as Map);
        m['ownerId'] = targetOwnerId;
        final d = Deduction.fromCloudJson(m).copyWith(syncStatus: 1);
        await txn.insert('deductions', d.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
        imported++;
      }
    });

    return imported;
  }

  Future<void> clearOwnerData(String ownerId) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('deductions', where: 'owner_id = ?', whereArgs: [ownerId]);
      await txn.delete('work_logs', where: 'owner_id = ?', whereArgs: [ownerId]);
      await txn.delete('workers', where: 'owner_id = ?', whereArgs: [ownerId]);
    });
  }
}
