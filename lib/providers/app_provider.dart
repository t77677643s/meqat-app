import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../core/constants.dart';
import '../core/localization.dart';
import '../core/time_utils.dart';
import '../models/app_settings.dart';
import '../models/deduction.dart';
import '../models/report_summary.dart';
import '../models/site.dart';
import '../models/work_log.dart';
import '../models/worker.dart';
import '../services/auth_service.dart';
import '../services/cloud_sync_service.dart';
import '../services/database_service.dart';
import '../services/export_service.dart';

class AppProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;
  final AuthService _auth = AuthService.instance;
  final CloudSyncService _sync = CloudSyncService.instance;
  final Uuid _uuid = const Uuid();

  SharedPreferences? _prefs;
  StreamSubscription<List<ConnectivityResult>>? _connSub;

  AppSettings _settings = const AppSettings();
  List<Site> _sites = [];
  List<Worker> _workers = [];
  List<WorkLog> _workLogs = [];
  List<Deduction> _deductions = [];

  bool _isLoading = true;
  bool _isSyncing = false;
  bool _isOnline = true;
  int _pendingSyncCount = 0;

  int _currentTab = 0;
  String? _preselectedReportWorkerId;

  AppSettings get settings => _settings;
  AppStrings get s => AppStrings(_settings.languageCode);
  bool get isAr => _settings.isArabic;
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  bool get isOnline => _isOnline;
  int get pendingSyncCount => _pendingSyncCount;
  bool get isFirebaseConfigured => _auth.isFirebaseConfigured;
  bool get isSignedInWithGoogle => _auth.currentUser != null && !_settings.isGuestSession;
  String? get userEmail => _auth.currentUser?.email;
  String? get userDisplayName => _auth.currentUser?.displayName;
  String? get userPhotoUrl => _auth.currentUser?.photoURL;

  String get activeOwnerId {
    final user = _auth.currentUser;
    if (user != null && !_settings.isGuestSession) {
      return user.uid;
    }
    return AppConstants.guestOwnerId;
  }

  List<Site> get sites => List.unmodifiable(_sites);
  List<Worker> get workers => List.unmodifiable(_workers);
  List<WorkLog> get workLogs => List.unmodifiable(_workLogs);
  List<Deduction> get deductions => List.unmodifiable(_deductions);
  List<WorkLog> get activeShifts =>
      _workLogs.where((l) => l.isActiveShift && !l.isDeleted).toList();

  int get currentTab => _currentTab;
  String? get preselectedReportWorkerId => _preselectedReportWorkerId;

  void setTab(int index, {String? reportWorkerId}) {
    _currentTab = index;
    if (reportWorkerId != null) {
      _preselectedReportWorkerId = reportWorkerId;
    }
    notifyListeners();
  }

  void clearPreselectedReportWorker() {
    _preselectedReportWorkerId = null;
  }

  Site? siteById(String? id) {
    if (id == null) return null;
    for (final site in _sites) {
      if (site.id == id) return site;
    }
    return null;
  }

  Worker? workerById(String id) {
    for (final w in _workers) {
      if (w.id == id) return w;
    }
    return null;
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    _prefs = await SharedPreferences.getInstance();
    await _auth.initialize();

    final lang = _prefs?.getString('lang') ?? 'ar';
    final themeIdx = _prefs?.getInt('theme_mode') ?? ThemeMode.system.index;
    final currency = _prefs?.getString('currency') ?? 'YER';
    final dateFmt = _prefs?.getString('date_format') ?? 'yyyy/MM/dd';
    final defaultRate = _prefs?.getDouble('default_hourly_rate') ?? 0;
    final lastSyncStr = _prefs?.getString('last_sync_at');
    final hasChosenAuth = _prefs?.getBool('has_chosen_auth') ?? false;
    final isGuest = _prefs?.getBool('is_guest_session') ?? true;

    _settings = AppSettings(
      languageCode: lang,
      themeMode: ThemeMode.values[themeIdx.clamp(0, 2)],
      currencyCode: currency,
      dateFormat: dateFmt,
      defaultHourlyRate: defaultRate,
      lastSyncAt: lastSyncStr != null ? DateTime.tryParse(lastSyncStr) : null,
      hasCompletedAuthChoice: hasChosenAuth,
      isGuestSession: _auth.currentUser == null ? true : isGuest,
    );

    _isOnline = await _sync.isOnline();
    _connSub?.cancel();
    _connSub = Connectivity().onConnectivityChanged.listen((results) async {
      final online = results.any((r) => r != ConnectivityResult.none);
      final wasOffline = !_isOnline;
      _isOnline = online;
      notifyListeners();
      if (online && wasOffline && isSignedInWithGoogle) {
        await syncNow();
      }
    });

    await reloadAll();
    _isLoading = false;
    notifyListeners();

    if (isSignedInWithGoogle && _isOnline) {
      unawaited(syncNow());
    }
  }

  @override
  void dispose() {
    _connSub?.cancel();
    super.dispose();
  }

  Future<void> reloadAll() async {
    final owner = activeOwnerId;
    _sites = await _db.getSites(owner);
    _workers = await _db.getWorkers(owner);
    _workLogs = await _db.getWorkLogs(owner);
    _deductions = await _db.getDeductions(owner);
    _pendingSyncCount = await _db.countPendingSync(owner);
    notifyListeners();
  }

  // -------------------- Auth & Session --------------------

  Future<void> continueAsGuest() async {
    await _prefs?.setBool('has_chosen_auth', true);
    await _prefs?.setBool('is_guest_session', true);
    _settings = _settings.copyWith(
      hasCompletedAuthChoice: true,
      isGuestSession: true,
    );
    await reloadAll();
  }

  Future<AuthResult> signInWithGoogle({bool migrateGuestData = true}) async {
    final res = await _auth.signInWithGoogle();
    if (!res.success || res.user == null) return res;

    final uid = res.user!.uid;
    if (migrateGuestData) {
      final hasGuest = await _db.hasLocalData(AppConstants.guestOwnerId);
      if (hasGuest) {
        await _db.reassignOwner(AppConstants.guestOwnerId, uid);
      }
    }

    await _prefs?.setBool('has_chosen_auth', true);
    await _prefs?.setBool('is_guest_session', false);
    _settings = _settings.copyWith(
      hasCompletedAuthChoice: true,
      isGuestSession: false,
    );
    await reloadAll();
    unawaited(syncNow());
    return res;
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await _prefs?.setBool('has_chosen_auth', false);
    await _prefs?.setBool('is_guest_session', true);
    _settings = _settings.copyWith(
      hasCompletedAuthChoice: false,
      isGuestSession: true,
    );
    await reloadAll();
  }

  Future<bool> hasGuestDataToMigrate() async {
    return _db.hasLocalData(AppConstants.guestOwnerId);
  }

  Future<SyncResult> syncNow() async {
    if (!isSignedInWithGoogle || _isSyncing) {
      return const SyncResult(success: false, message: 'Not ready');
    }
    _isSyncing = true;
    notifyListeners();

    final result = await _sync.syncForUser(activeOwnerId);
    _isSyncing = false;
    if (result.success) {
      final now = DateTime.now();
      await _prefs?.setString('last_sync_at', now.toIso8601String());
      _settings = _settings.copyWith(lastSyncAt: now);
      await reloadAll();
    } else {
      notifyListeners();
    }
    return result;
  }

  void _autoSyncIfReady() {
    if (isSignedInWithGoogle && _isOnline) {
      unawaited(syncNow());
    }
  }

  // -------------------- Sites CRUD --------------------

  Future<Site> addSite({
    required String name,
    String siteNumber = '',
    String? photoPath,
  }) async {
    final now = DateTime.now();
    final site = Site(
      id: _uuid.v4(),
      ownerId: activeOwnerId,
      name: name.trim(),
      siteNumber: siteNumber.trim(),
      photoPath: photoPath,
      createdAt: now,
      updatedAt: now,
      syncStatus: 1,
    );
    await _db.upsertSite(site);
    await reloadAll();
    _autoSyncIfReady();
    return site;
  }

  Future<void> updateSite(Site site) async {
    final updated = site.copyWith(
      name: site.name.trim(),
      siteNumber: site.siteNumber.trim(),
      updatedAt: DateTime.now(),
      syncStatus: 1,
    );
    await _db.upsertSite(updated);
    await reloadAll();
    _autoSyncIfReady();
  }

  Future<void> deleteSite(String siteId) async {
    await _db.softDeleteSite(siteId);
    await reloadAll();
    _autoSyncIfReady();
  }

  SiteStats statsForSite(Site site) {
    return SiteStats.compute(
      site: site,
      workers: _workers,
      allLogs: _workLogs,
    );
  }

  // -------------------- Workers CRUD --------------------

  Future<Worker> addWorker({
    required String name,
    String? phone,
    String? role,
    String? photoPath,
    double hourlyRate = 0,
  }) async {
    final now = DateTime.now();
    final worker = Worker(
      id: _uuid.v4(),
      ownerId: activeOwnerId,
      name: name.trim(),
      phone: phone?.trim().isEmpty == true ? null : phone?.trim(),
      role: role?.trim().isEmpty == true ? null : role?.trim(),
      photoPath: photoPath,
      hourlyRate: hourlyRate,
      createdAt: now,
      updatedAt: now,
      syncStatus: 1,
    );
    await _db.upsertWorker(worker);
    await reloadAll();
    _autoSyncIfReady();
    return worker;
  }

  Future<void> updateWorker(Worker worker) async {
    final updated = worker.copyWith(
      name: worker.name.trim(),
      updatedAt: DateTime.now(),
      syncStatus: 1,
    );
    await _db.upsertWorker(updated);
    await reloadAll();
    _autoSyncIfReady();
  }

  Future<void> deleteWorker(String workerId) async {
    await _db.softDeleteWorker(workerId);
    await reloadAll();
    _autoSyncIfReady();
  }

  // -------------------- Work Logs CRUD --------------------

  Future<WorkLog> saveWorkLog({
    String? id,
    required String workerId,
    String? siteId,
    required DateTime workDate,
    required DateTime startDateTime,
    DateTime? endDateTime,
    required String startPeriod,
    String? endPeriod,
    required String location,
    required String taskDescription,
    String? notes,
    DateTime? createdAt,
  }) async {
    final now = DateTime.now();
    final startTrunc = TimeUtils.truncateToMinute(startDateTime);
    final endTrunc =
        endDateTime != null ? TimeUtils.truncateToMinute(endDateTime) : null;
    final duration = TimeUtils.calculateDurationMinutes(startTrunc, endTrunc);

    final linkedSite = siteById(siteId);
    final resolvedLocation = location.trim().isNotEmpty
        ? location.trim()
        : (linkedSite?.name ?? '');

    final log = WorkLog(
      id: id ?? _uuid.v4(),
      ownerId: activeOwnerId,
      workerId: workerId,
      siteId: siteId,
      workDate: TimeUtils.dateKey(workDate),
      startDateTime: startTrunc,
      endDateTime: endTrunc,
      startPeriod: startPeriod,
      endPeriod: endTrunc != null
          ? (endPeriod ?? TimeUtils.detectPeriodKey(endTrunc.hour, endTrunc.minute))
          : null,
      location: resolvedLocation,
      taskDescription: taskDescription.trim(),
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      durationMinutes: duration,
      createdAt: createdAt ?? now,
      updatedAt: now,
      syncStatus: 1,
    );
    await _db.upsertWorkLog(log);
    await reloadAll();
    _autoSyncIfReady();
    return log;
  }

  /// One-tap real-time clock-out using current device clock.
  Future<WorkLog> clockOutNow(WorkLog log) async {
    final now = TimeUtils.truncateToMinute(DateTime.now());
    final end = now.isBefore(log.startDateTime)
        ? log.startDateTime
        : now;
    final updated = log.copyWith(
      endDateTime: end,
      endPeriod: TimeUtils.detectPeriodKey(end.hour, end.minute),
      durationMinutes: TimeUtils.calculateDurationMinutes(log.startDateTime, end),
      updatedAt: DateTime.now(),
      syncStatus: 1,
    );
    await _db.upsertWorkLog(updated);
    await reloadAll();
    _autoSyncIfReady();
    return updated;
  }

  Future<void> deleteWorkLog(String logId) async {
    await _db.softDeleteWorkLog(logId);
    await reloadAll();
    _autoSyncIfReady();
  }

  // -------------------- Deductions CRUD --------------------

  Future<Deduction> saveDeduction({
    String? id,
    required String workerId,
    required DateTime deductionDate,
    required int durationMinutes,
    required String reason,
    String? notes,
    DateTime? createdAt,
  }) async {
    final now = DateTime.now();
    final ded = Deduction(
      id: id ?? _uuid.v4(),
      ownerId: activeOwnerId,
      workerId: workerId,
      deductionDate: TimeUtils.dateKey(deductionDate),
      durationMinutes: durationMinutes,
      reason: reason.trim(),
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      createdAt: createdAt ?? now,
      updatedAt: now,
      syncStatus: 1,
    );
    await _db.upsertDeduction(ded);
    await reloadAll();
    _autoSyncIfReady();
    return ded;
  }

  Future<void> deleteDeduction(String deductionId) async {
    await _db.softDeleteDeduction(deductionId);
    await reloadAll();
    _autoSyncIfReady();
  }

  // -------------------- Stats & Reports --------------------

  WorkerStats statsForWorker(Worker worker) {
    final wLogs = _workLogs.where((l) => l.workerId == worker.id).toList();
    final wDeds = _deductions.where((d) => d.workerId == worker.id).toList();
    return WorkerStats.compute(worker: worker, logs: wLogs, deductions: wDeds);
  }

  ReportSummary buildReport({
    DateTime? from,
    DateTime? to,
    String? workerId,
    String? siteId,
  }) {
    final fromKey = from != null ? TimeUtils.dateKey(from) : null;
    final toKey = to != null ? TimeUtils.dateKey(to) : null;

    final filteredWorkers = workerId != null
        ? _workers.where((w) => w.id == workerId).toList()
        : _workers;

    final filteredLogs = _workLogs.where((l) {
      if (workerId != null && l.workerId != workerId) return false;
      if (siteId != null && l.siteId != siteId) return false;
      if (fromKey != null && l.workDate.compareTo(fromKey) < 0) return false;
      if (toKey != null && l.workDate.compareTo(toKey) > 0) return false;
      return true;
    }).toList();

    final filteredDeds = _deductions.where((d) {
      if (workerId != null && d.workerId != workerId) return false;
      if (fromKey != null && d.deductionDate.compareTo(fromKey) < 0) return false;
      if (toKey != null && d.deductionDate.compareTo(toKey) > 0) return false;
      return true;
    }).toList();

    return ReportSummary.build(
      workers: filteredWorkers,
      logs: filteredLogs,
      deductions: filteredDeds,
    );
  }

  // -------------------- Settings --------------------

  Future<void> setLanguage(String code) async {
    await _prefs?.setString('lang', code);
    _settings = _settings.copyWith(languageCode: code);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs?.setInt('theme_mode', mode.index);
    _settings = _settings.copyWith(themeMode: mode);
    notifyListeners();
  }

  Future<void> setCurrency(String code) async {
    await _prefs?.setString('currency', code);
    _settings = _settings.copyWith(currencyCode: code);
    notifyListeners();
  }

  Future<void> setDateFormat(String pattern) async {
    await _prefs?.setString('date_format', pattern);
    _settings = _settings.copyWith(dateFormat: pattern);
    notifyListeners();
  }

  Future<void> setDefaultHourlyRate(double rate) async {
    await _prefs?.setDouble('default_hourly_rate', rate);
    _settings = _settings.copyWith(defaultHourlyRate: rate);
    notifyListeners();
  }

  // -------------------- Backup / Restore --------------------

  Future<File> exportBackupJson() async {
    final data = await _db.exportBackup(activeOwnerId);
    return ExportService.instance.exportJsonBackup(data, shareNow: true);
  }

  Future<int?> importBackupJson() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (files.isEmpty) return null;
    final picked = files.first;
    final content = picked.path != null
        ? await File(picked.path!).readAsString()
        : await picked.xFile.readAsString();
    final decoded = jsonDecode(content) as Map<String, dynamic>;
    final count = await _db.importBackup(decoded, activeOwnerId);
    await reloadAll();
    _autoSyncIfReady();
    return count;
  }

  Future<void> clearAllLocalData() async {
    await _db.clearOwnerData(activeOwnerId);
    await reloadAll();
  }
}
