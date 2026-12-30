/// Bilingual (Arabic RTL / English LTR) localization helper for Meqat.
class AppStrings {
  final String lang;
  const AppStrings(this.lang);

  bool get isAr => lang == 'ar';

  String tr(String ar, String en) => isAr ? ar : en;

  // Brand
  String get appName => tr('ميقات', 'Meqat');
  String get appTagline =>
      tr('إدارة المواقع والعمال وساعات العمل والخصومات', 'Sites, Workforce, Hours & Deductions');

  // Navigation (Section "العمال" renamed to "السجل" everywhere)
  String get navHome => tr('الرئيسية', 'Home');
  String get navRecords => tr('السجل', 'Records');
  String get navReports => tr('التقارير', 'Reports');
  String get navSettings => tr('الإعدادات', 'Settings');

  // Common actions
  String get save => tr('حفظ', 'Save');
  String get cancel => tr('إلغاء', 'Cancel');
  String get edit => tr('تعديل', 'Edit');
  String get delete => tr('حذف', 'Delete');
  String get confirm => tr('تأكيد', 'Confirm');
  String get close => tr('إغلاق', 'Close');
  String get search => tr('بحث', 'Search');
  String get optional => tr('اختياري', 'Optional');
  String get all => tr('الكل', 'All');
  String get add => tr('إضافة', 'Add');
  String get ok => tr('حسناً', 'OK');
  String get yes => tr('نعم', 'Yes');
  String get no => tr('لا', 'No');
  String get retry => tr('إعادة المحاولة', 'Retry');
  String get clear => tr('مسح', 'Clear');
  String get done => tr('تم', 'Done');

  // Periods
  String get daily => tr('يومي', 'Daily');
  String get weekly => tr('أسبوعي', 'Weekly');
  String get monthly => tr('شهري', 'Monthly');
  String get yearly => tr('سنوي', 'Yearly');
  String get customRange => tr('فترة مخصصة', 'Custom');
  String get allTime => tr('الكل', 'All');

  // Auth / Login
  String get welcomeTitle => tr('مرحباً بك في ميقات', 'Welcome to Meqat');
  String get welcomeSubtitle => tr(
        'نظّم مواقع العمل والعمال وفتراتهم بضغطة زر واحدة واحسب الساعات والدقائق والخصومات بدقة عالية.',
        'Organize work sites, workers, and shifts in one tap with exact hour, minute, and deduction math.',
      );
  String get signInGoogle =>
      tr('تسجيل الدخول بحساب Google', 'Continue with Google');
  String get continueGuest =>
      tr('الدخول كزائر (حفظ محلي على الهاتف)', 'Continue as Guest (Local Storage)');
  String get guestNotice => tr(
        'يتم حفظ البيانات محلياً على جهازك ويمكنك ربط حساب Google لاحقاً ونقل بياناتك بأمان.',
        'Data is stored locally on your device. You can link a Google account later and transfer your data.',
      );
  String get firebaseMissingTitle => tr(
        'الربط السحابي (Firebase) غير مهيأ بعد',
        'Cloud Sync (Firebase) Not Configured Yet',
      );
  String get firebaseMissingBody => tr(
        'تم دمج Google Sign-In وCloud Firestore بالكامل في التطبيق، لكن تفعيلهما يتطلب إضافة ملف google-services.json وتفعيل بصمة SHA-1 في مشروع Firebase الخاص بك. راجع ملف SETUP_FIREBASE.md. يمكنك الآن استخدام التطبيق بالكامل كزائر مع حفظ محلي دائم ونسخ احتياطي.',
        'Google Sign-In and Cloud Firestore are integrated, but activating them requires adding your Firebase google-services.json and SHA-1 fingerprint. See SETUP_FIREBASE.md. You can use all features now as a Guest with permanent local storage and backup.',
      );
  String get signOut => tr('تسجيل الخروج', 'Sign Out');
  String get switchAccount => tr('تبديل الحساب', 'Switch Account');
  String get linkGoogle => tr('ربط حساب Google ونقل البيانات', 'Link Google & Transfer Data');
  String get guestMode => tr('وضع الزائر', 'Guest Mode');
  String get cloudAccount => tr('حساب Google متصل', 'Google Connected');

  // Home
  String get dashboardSubtitle => tr('ملخص الأداء وساعات العمل', 'Workforce & time overview');
  String get totalSites => tr('إجمالي المواقع', 'Total Sites');
  String get totalWorkers => tr('إجمالي العمال', 'Total Workers');
  String get totalHours => tr('إجمالي الساعات', 'Total Hours');
  String get totalMinutes => tr('إجمالي الدقائق', 'Total Minutes');
  String get totalDeductions => tr('إجمالي الخصومات', 'Deductions');
  String get netHours => tr('صافي ساعات العمل', 'Net Hours');
  String get workDays => tr('أيام العمل', 'Work Days');
  String get latestLogs => tr('آخر الأعمال المسجلة', 'Recent Work Logs');
  String get activeNow => tr('قيد العمل الآن', 'Active Now');
  String get searchWorkerHint => tr('ابحث عن عامل باسمه...', 'Search worker by name...');
  String get searchSiteHint => tr('ابحث عن موقع باسمه أو رقمه...', 'Search site by name or number...');
  String get noActiveShifts => tr('لا يوجد عمال قيد العمل حالياً', 'No active shifts');
  String get quickClockOut => tr('تسجيل خروج الآن', 'Clock Out Now');

  // Records / Sites section
  String get recordsTitle => tr('السجل', 'Records');
  String get sitesTab => tr('المواقع', 'Sites');
  String get workersDirectoryTab => tr('العمال المسجلون', 'Workers');
  String get addSite => tr('إضافة موقع جديد', 'Add Site');
  String get editSite => tr('تعديل بيانات الموقع', 'Edit Site');
  String get siteName => tr('اسم الموقع أو مكان العمل / البيت', 'Site / Workplace Name');
  String get siteNameHint => tr('مثال: بيت عمي محمد', 'e.g. Uncle Mohammed House');
  String get siteNumber => tr('رقم الموقع', 'Site Number');
  String get siteNumberHint => tr('مثال: 101', 'e.g. 101');
  String get siteNameRequired => tr('يرجى إدخال اسم الموقع', 'Please enter site name');
  String get sitePhoto => tr('صورة الموقع', 'Site Photo');
  String get deleteSiteConfirm => tr(
        'سيتم حذف هذا الموقع من السجل مع الاحتفاظ بسجلات ساعات العمال التاريخية دون فقدانها. هل أنت متأكد؟',
        'This site will be deleted while preserving historical worker logs. Are you sure?',
      );
  String get noSitesYet => tr('لا توجد مواقع مسجلة بعد', 'No sites yet');
  String get noSitesSubtitle => tr(
        'اضغط على زر (+) الدائري بالأسفل لإضافة أول موقع أو مكان عمل.',
        'Tap the circular (+) button below to add your first work site.',
      );
  String get workersInSite => tr('العمال في هذا الموقع', 'Workers at this site');
  String get addWorkerToSite => tr('إضافة عامل', 'Add Worker');
  String get addWorkPeriod => tr('إضافة فترة عمل', 'Add Work Period');
  String get chooseWorkerTitle => tr('اختر عاملاً لإضافته للموقع', 'Select a Worker');
  String get noWorkersInSiteYet => tr(
        'لم يتم إضافة عمال إلى هذا الموقع بعد',
        'No workers added to this site yet',
      );
  String get noWorkersInSiteSubtitle => tr(
        'اضغط على زر «إضافة عامل» لاختيار عامل وإدخال فترة العمل الخاصة به في هذا الموقع.',
        'Tap "Add Worker" to select a worker and record their work period at this site.',
      );
  String get createNewWorkerInline => tr('تسجيل عامل جديد', 'Create New Worker');
  String get siteBadgeLabel => tr('الموقع', 'Site');
  String get workerBadgeLabel => tr('العامل', 'Worker');
  String get shiftsCount => tr('فترات', 'shifts');

  // Workers (entities inside Records & Site flow)
  String get addWorker => tr('إضافة عامل جديد', 'Add Worker');
  String get editWorker => tr('تعديل بيانات العامل', 'Edit Worker');
  String get workerName => tr('اسم العامل', 'Worker Name');
  String get workerNameHint => tr('مثال: سعيد عوض', 'e.g. Saeed Awad');
  String get workerPhone => tr('رقم الهاتف', 'Phone Number');
  String get workerRole => tr('المهنة / التخصص', 'Role / Trade');
  String get hourlyRate => tr('أجر الساعة', 'Hourly Rate');
  String get pickPhoto => tr('اختيار صورة', 'Choose Photo');
  String get camera => tr('الكاميرا', 'Camera');
  String get gallery => tr('المعرض', 'Gallery');
  String get removePhoto => tr('إزالة الصورة', 'Remove Photo');
  String get deleteWorkerConfirm => tr(
        'سيتم حذف العامل وجميع سجلات عمله وخصوماته. هل أنت متأكد؟',
        'This will delete the worker and all associated work logs and deductions. Are you sure?',
      );
  String get workerNameRequired => tr('يرجى إدخال اسم العامل', 'Please enter worker name');
  String get noWorkersYet => tr('لا يوجد عمال مسجلون بعد', 'No workers yet');
  String get noWorkersSubtitle => tr(
        'يمكنك تسجيل العمال من تبويب «العمال المسجلون» داخل قسم السجل.',
        'Add workers from the Workers tab inside Records.',
      );

  // Worker Profile
  String get workLogsTab => tr('سجلات العمل', 'Work Logs');
  String get deductionsTab => tr('الخصومات', 'Deductions');
  String get addWork => tr('إضافة فترة عمل', 'Add Work Period');
  String get addDeduction => tr('إضافة خصم', 'Add Deduction');
  String get workerReports => tr('تقارير العامل', 'Worker Report');
  String get noLogsYet => tr('لا توجد سجلات عمل بعد', 'No work logs yet');
  String get noDeductionsYet => tr('لا توجد خصومات مسجلة', 'No deductions recorded');
  String get activeShiftBanner => tr(
        'بدأ العمل ولم يتم تسجيل خروجه بعد',
        'Started work — clock-out not recorded yet',
      );
  String get estimatedEarnings => tr('المبلغ التقديري', 'Est. Earnings');

  // Work Entry
  String get newWorkTitle => tr('تسجيل فترة عمل', 'New Work Period');
  String get editWorkTitle => tr('تعديل فترة العمل', 'Edit Work Period');
  String get workDate => tr('تاريخ العمل', 'Work Date');
  String get startTime => tr('وقت بداية العمل', 'Start Time');
  String get endTime => tr('وقت نهاية العمل', 'End Time');
  String get clockInNow => tr('تسجيل البداية الآن', 'Clock In Now');
  String get clockOutNow => tr('تسجيل الخروج الآن', 'Clock Out Now');
  String get timePeriod => tr('الفترة الزمنية', 'Period');
  String get autoDetected => tr('تلقائي', 'Auto');
  String get workLocation => tr('مكان العمل / تفاصيل الموقع', 'Work Location / Area');
  String get workLocationHint => tr('مثال: غرفة الكهرباء', 'e.g. Electrical Room');
  String get taskDescription => tr('وصف المهمة أو تفاصيل العمل', 'Task Description');
  String get taskDescriptionHint => tr('مثال: تمديد الألواح والتوصيل', 'e.g. Panel installation & wiring');
  String get notes => tr('ملاحظات إضافية', 'Additional Notes');
  String get calculatedDuration => tr('مدة العمل المحسوبة', 'Calculated Duration');
  String get crossesMidnightNote => tr(
        'يمتد العمل إلى ما بعد منتصف الليل (+يوم واحد)',
        'Shift crosses midnight (+1 day)',
      );
  String get openShiftNote => tr(
        'يمكن ترك وقت النهاية فارغاً وتسجيله لاحقاً عند انتهاء العمل.',
        'You can leave end time empty and clock out later.',
      );
  String get startRequired => tr(
        'يرجى تسجيل وقت بداية العمل أولاً',
        'Please set the start time first',
      );
  String get deleteWorkConfirm => tr(
        'هل أنت متأكد من حذف فترة العمل هذه؟',
        'Are you sure you want to delete this work period?',
      );
  String get notClockedOutYet => tr('لم يُسجّل الخروج بعد', 'In progress');
  String get clearEndTime => tr('مسح وقت النهاية', 'Clear End Time');

  // Deduction
  String get newDeductionTitle => tr('إضافة خصم جديد', 'New Deduction');
  String get editDeductionTitle => tr('تعديل الخصم', 'Edit Deduction');
  String get deductionDate => tr('تاريخ الخصم', 'Deduction Date');
  String get deductionDuration => tr('مدة الخصم', 'Deduction Duration');
  String get minutesOnly => tr('دقائق', 'Minutes');
  String get hoursOnly => tr('ساعات', 'Hours');
  String get hoursAndMinutes => tr('ساعات ودقائق', 'Hours & Min');
  String get hoursLabel => tr('ساعات', 'Hours');
  String get minutesLabel => tr('دقائق', 'Minutes');
  String get deductionReason => tr('سبب الخصم', 'Reason');
  String get deductionReasonHint => tr('مثال: تأخير صباحي / استراحة إضافية', 'e.g. Late arrival / extra break');
  String get deductionInvalidDuration => tr(
        'يجب أن تكون مدة الخصم أكبر من صفر',
        'Deduction duration must be greater than zero',
      );
  String get deleteDeductionConfirm => tr(
        'هل أنت متأكد من حذف هذا الخصم؟',
        'Are you sure you want to delete this deduction?',
      );

  // Reports
  String get reportsTitle => tr('التقارير والإحصائيات', 'Reports & Analytics');
  String get allWorkersReport => tr('جميع العمال', 'All Workers');
  String get selectWorker => tr('اختر العامل', 'Select Worker');
  String get fromDate => tr('من تاريخ', 'From Date');
  String get toDate => tr('إلى تاريخ', 'To Date');
  String get exportPdf => tr('تصدير PDF', 'Export PDF');
  String get exportExcel => tr('تصدير Excel', 'Export Excel');
  String get printReport => tr('طباعة', 'Print');
  String get shareReport => tr('مشاركة', 'Share');
  String get workerSummary => tr('ملخص العمال', 'Workers Summary');
  String get detailedRecords => tr('تفاصيل السجلات والأماكن', 'Detailed Logs & Locations');

  // Settings
  String get settingsTitle => tr('الإعدادات', 'Settings');
  String get accountSection => tr('الحساب والمزامنة', 'Account & Cloud Sync');
  String get backupSection => tr('النسخ الاحتياطي والبيانات', 'Backup & Data');
  String get appearanceSection => tr('اللغة والمظهر', 'Language & Appearance');
  String get regionalSection => tr('العملة والتاريخ', 'Currency & Date');
  String get aboutSection => tr('حول التطبيق', 'About');
  String get syncNow => tr('مزامنة الآن', 'Sync Now');
  String get lastSync => tr('آخر مزامنة', 'Last Sync');
  String get neverSynced => tr('لم تتم المزامنة بعد', 'Not synced yet');
  String get pendingSync => tr('سجلات بانتظار المزامنة', 'Pending sync');
  String get backupJson => tr('نسخ احتياطي (تصدير JSON)', 'Backup (Export JSON)');
  String get restoreJson => tr('استعادة البيانات (استيراد JSON)', 'Restore Data (Import JSON)');
  String get language => tr('اللغة', 'Language');
  String get theme => tr('المظهر', 'Theme');
  String get lightMode => tr('نهاري', 'Light');
  String get darkMode => tr('ليلي', 'Dark');
  String get systemMode => tr('تلقائي', 'System');
  String get currency => tr('العملة', 'Currency');
  String get dateFormat => tr('تنسيق التاريخ', 'Date Format');
  String get defaultHourlyRate => tr('أجر الساعة الافتراضي', 'Default Hourly Rate');
  String get online => tr('متصل بالإنترنت', 'Online');
  String get offline => tr('غير متصل (وضع العمل دون إنترنت)', 'Offline Mode');
  String get exportSuccess => tr('تم تصدير الملف بنجاح', 'File exported successfully');
  String get importSuccess => tr('تمت استعادة البيانات بنجاح', 'Data restored successfully');
  String get deleteAllData => tr('مسح جميع البيانات المحلية', 'Clear Local Data');
}
