import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../models/deduction.dart';
import '../models/site.dart';
import '../models/work_log.dart';
import '../models/worker.dart';
import 'auth_service.dart';
import 'database_service.dart';

class SyncResult {
  final bool success;
  final int uploaded;
  final int downloaded;
  final String? message;

  const SyncResult({
    required this.success,
    this.uploaded = 0,
    this.downloaded = 0,
    this.message,
  });
}

/// Offline-first Firestore synchronization engine.
///
/// Stores each user's data isolated under `/users/{uid}/`:
/// - `/users/{uid}/sites/{id}`
/// - `/users/{uid}/workers/{id}`
/// - `/users/{uid}/work_logs/{id}`
/// - `/users/{uid}/deductions/{id}`
///
/// Conflict strategy: idempotent UUID upsert + Last-Write-Wins via `updatedAt`.
class CloudSyncService {
  CloudSyncService._();
  static final CloudSyncService instance = CloudSyncService._();

  final DatabaseService _db = DatabaseService.instance;

  Future<bool> isOnline() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      return false;
    }
  }

  Future<SyncResult> syncForUser(String uid) async {
    if (!AuthService.instance.isFirebaseConfigured) {
      return const SyncResult(
        success: false,
        message: 'Firebase not configured',
      );
    }
    if (AuthService.instance.currentUser?.uid != uid) {
      return const SyncResult(
        success: false,
        message: 'User not signed in',
      );
    }
    if (!await isOnline()) {
      return const SyncResult(
        success: false,
        message: 'Offline',
      );
    }

    int uploaded = 0;
    int downloaded = 0;

    try {
      final firestore = FirebaseFirestore.instance;
      final userDoc = firestore.collection('users').doc(uid);

      // 1. Push pending sites
      final pendingSites = await _db.getPendingSites(uid);
      for (final s in pendingSites) {
        await userDoc.collection('sites').doc(s.id).set(s.toCloudJson(), SetOptions(merge: true));
        await _db.markSynced('sites', s.id);
        uploaded++;
      }

      // 2. Push pending workers
      final pendingWorkers = await _db.getPendingWorkers(uid);
      for (final w in pendingWorkers) {
        await userDoc.collection('workers').doc(w.id).set(w.toCloudJson(), SetOptions(merge: true));
        await _db.markSynced('workers', w.id);
        uploaded++;
      }

      // 3. Push pending work logs
      final pendingLogs = await _db.getPendingWorkLogs(uid);
      for (final l in pendingLogs) {
        await userDoc.collection('work_logs').doc(l.id).set(l.toCloudJson(), SetOptions(merge: true));
        await _db.markSynced('work_logs', l.id);
        uploaded++;
      }

      // 4. Push pending deductions
      final pendingDeds = await _db.getPendingDeductions(uid);
      for (final d in pendingDeds) {
        await userDoc.collection('deductions').doc(d.id).set(d.toCloudJson(), SetOptions(merge: true));
        await _db.markSynced('deductions', d.id);
        uploaded++;
      }

      // 5. Pull remote sites (preserve local photo paths!)
      final localSites = {
        for (final s in await _db.getSites(uid, includeDeleted: true)) s.id: s,
      };
      final remoteSitesSnap = await userDoc.collection('sites').get();
      for (final doc in remoteSitesSnap.docs) {
        final existing = localSites[doc.id];
        final remote = Site.fromCloudJson(
          doc.data(),
          existingPhotoPath: existing?.photoPath,
        );
        if (existing == null || remote.updatedAt.isAfter(existing.updatedAt)) {
          await _db.upsertSite(remote);
          downloaded++;
        }
      }

      // 6. Pull remote workers (preserve local photo paths!)
      final localWorkers = {
        for (final w in await _db.getWorkers(uid, includeDeleted: true)) w.id: w,
      };
      final remoteWorkersSnap = await userDoc.collection('workers').get();
      for (final doc in remoteWorkersSnap.docs) {
        final existing = localWorkers[doc.id];
        final remote = Worker.fromCloudJson(
          doc.data(),
          existingPhotoPath: existing?.photoPath,
        );
        if (existing == null || remote.updatedAt.isAfter(existing.updatedAt)) {
          await _db.upsertWorker(remote);
          downloaded++;
        }
      }

      // 7. Pull remote work logs
      final localLogs = {
        for (final l in await _db.getWorkLogs(uid, includeDeleted: true)) l.id: l,
      };
      final remoteLogsSnap = await userDoc.collection('work_logs').get();
      for (final doc in remoteLogsSnap.docs) {
        final existing = localLogs[doc.id];
        final remote = WorkLog.fromCloudJson(doc.data());
        if (existing == null || remote.updatedAt.isAfter(existing.updatedAt)) {
          await _db.upsertWorkLog(remote);
          downloaded++;
        }
      }

      // 8. Pull remote deductions
      final localDeds = {
        for (final d in await _db.getDeductions(uid, includeDeleted: true)) d.id: d,
      };
      final remoteDedsSnap = await userDoc.collection('deductions').get();
      for (final doc in remoteDedsSnap.docs) {
        final existing = localDeds[doc.id];
        final remote = Deduction.fromCloudJson(doc.data());
        if (existing == null || remote.updatedAt.isAfter(existing.updatedAt)) {
          await _db.upsertDeduction(remote);
          downloaded++;
        }
      }

      return SyncResult(success: true, uploaded: uploaded, downloaded: downloaded);
    } catch (e) {
      return SyncResult(success: false, message: e.toString());
    }
  }
}
