import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/deduction.dart';
import '../models/site.dart';
import '../models/work_log.dart';
import '../models/worker.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  static const _dbName = 'meqat_workforce.db';
  static const _dbVersion = 2;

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
        await _createSitesTable(db);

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
            site_id TEXT,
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
            FOREIGN KEY (worker_id) REFERENCES workers (id) ON DELETE CASCADE,
            FOREIGN KEY (site_id) REFERENCES sites (id) ON DELETE SET NULL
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

        await db.execute('CREATE INDEX idx_sites_owner ON sites(owner_id, is_deleted)');
        await db.execute('CREATE INDEX idx_workers_owner ON workers(owner_id, is_deleted)');
        await db.execute('CREATE INDEX idx_logs_owner_worker ON work_logs(owner_id, worker_id, is_deleted)');
        await db.execute('CREATE INDEX idx_logs_site ON work_logs(site_id, is_deleted)');
        await db.execute('CREATE INDEX idx_logs_date ON work_logs(work_date)');
        await db.execute('CREATE INDEX idx_deds_owner_worker ON deductions(owner_id, worker_id, is_deleted)');
        await db.execute('CREATE INDEX idx_deds_date ON deductions(deduction_date)');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Safe non-destructive migration preserving 100% of v1 user data.
        if (oldVersion < 2) {
          await _createSitesTable(db);
          final cols = await db.rawQuery('PRAGMA table_info(work_logs)');
          final hasSiteId = cols.any((c) => c['name'] == 'site_id');
          if (!hasSiteId) {
            await db.execute('ALTER TABLE work_logs ADD COLUMN site_id TEXT');
          }
          await db.execute('CREATE INDEX IF NOT EXISTS idx_sites_owner ON sites(owner_id, is_deleted)');
          await db.execute('CREATE INDEX IF NOT EXISTS idx_logs_site ON work_logs(site_id, is_deleted)');
        }
      },
    );
  }

  Future<void> _createSitesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS sites (
        id TEXT PRIMARY KEY,
        owner_id TEXT NOT NULL,
        name TEXT NOT NULL,
        site_number TEXT NOT NULL DEFAULT '',
        photo_path TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        sync_status INTEGER NOT NULL DEFAULT 1,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // -------------------- Sites --------------------

  Future<List<Site>> getSites(String ownerId, {bool includeDeleted = false}) async {
    final db = await database;
    final where = includeDeleted ? 'owner_id = ?' : 'owner_id = ? AND is_deleted = 0';
    final rows = await db.query(
      'sites',
      where: where,
      whereArgs: [ownerId],
      orderBy: 'created_at DESC',
    );
    return rows.map(Site.fromMap).toList();
  }

  Future<Site?> getSiteById(String id) async {
    final db = await database;
    final rows = await db.query('sites', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return Site.fromMap(rows.first);
  }

  Future<void> upsertSite(Site site) async {
    final db = await database;
    await db.insert(
      'sites',
      site.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Soft-deletes the site while keeping workers' historical work logs intact
  /// (unlinking site_id so no worked hours or earnings are ever lost).
  Future<void> softDeleteSite(String siteId) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    await db.transaction((txn) async {
      await txn.update(
        'sites',
        {'is_deleted': 1, 'updated_at': now, 'sync_status': 1},
        where: 'id = ?',
        whereArgs: [siteId],
      );
      await txn.update(
        'work_logs',
        {'site_id': null, 'updated_at': now, 'sync_status': 1},
        where: 'site_id = ?',
        whereArgs: [siteId],
      );
    });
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

  Future<List<WorkLog>> getWorkLogs(
    String ownerId, {
    String? workerId,
    String? siteId,
    bool includeDeleted = false,
  }) async {
    final db = await database;
    final clauses = <String>['owner_id = ?'];
    final args = <Object?>[ownerId];
    if (!includeDeleted) clauses.add('is_deleted = 0');
    if (workerId != null) {
      clauses.add('worker_id = ?');
      args.add(workerId);
    }
    if (siteId != null) {
      clauses.add('site_id = ?');
      args.add(siteId);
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

  Future<List<Deduction>> getDeductions(
    String ownerId, {
    String? workerId,
    bool includeDeleted = false,
  }) async {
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
    final s = Sqflite.firstIntValue(await db.rawQuery(
          'SELECT COUNT(*) FROM sites WHERE owner_id = ? AND sync_status = 1',
          [ownerId],
        )) ??
        0;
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
    return s + w + l + d;
  }

  Future<List<Site>> getPendingSites(String ownerId) async {
    final db = await database;
    final rows = await db.query(
      'sites',
      where: 'owner_id = ? AND sync_status = 1',
      whereArgs: [ownerId],
    );
    return rows.map(Site.fromMap).toList();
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
      final sc = await txn.update(
        'sites',
        {'owner_id': toOwnerId, 'updated_at': now, 'sync_status': 1},
        where: 'owner_id = ?',
        whereArgs: [fromOwnerId],
      );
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
      return sc + wc + lc + dc;
    });
  }

  Future<bool> hasLocalData(String ownerId) async {
    final db = await database;
    final wCount = Sqflite.firstIntValue(await db.rawQuery(
          'SELECT COUNT(*) FROM workers WHERE owner_id = ? AND is_deleted = 0',
          [ownerId],
        )) ??
        0;
    final sCount = Sqflite.firstIntValue(await db.rawQuery(
          'SELECT COUNT(*) FROM sites WHERE owner_id = ? AND is_deleted = 0',
          [ownerId],
        )) ??
        0;
    return (wCount + sCount) > 0;
  }

  // -------------------- Backup / Restore --------------------

  Future<Map<String, dynamic>> exportBackup(String ownerId) async {
    final sites = await getSites(ownerId, includeDeleted: false);
    final workers = await getWorkers(ownerId, includeDeleted: false);
    final logs = await getWorkLogs(ownerId, includeDeleted: false);
    final deds = await getDeductions(ownerId, includeDeleted: false);
    return {
      'app': 'meqat',
      'schemaVersion': 2,
      'exportedAt': DateTime.now().toIso8601String(),
      'sites': sites.map((s) => s.toCloudJson()).toList(),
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

    final rawSites = (data['sites'] as List<dynamic>?) ?? const [];
    final rawWorkers = (data['workers'] as List<dynamic>?) ?? const [];
    final rawLogs = (data['workLogs'] as List<dynamic>?) ?? const [];
    final rawDeds = (data['deductions'] as List<dynamic>?) ?? const [];

    await db.transaction((txn) async {
      for (final item in rawSites) {
        final m = Map<String, dynamic>.from(item as Map);
        m['ownerId'] = targetOwnerId;
        final s = Site.fromCloudJson(m).copyWith(syncStatus: 1);
        await txn.insert('sites', s.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
        imported++;
      }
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
      await txn.delete('sites', where: 'owner_id = ?', whereArgs: [ownerId]);
    });
  }
}
