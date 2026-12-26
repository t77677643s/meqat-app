class AppCurrency {
  final String code;
  final String symbolAr;
  final String symbolEn;
  final String nameAr;
  final String nameEn;

  const AppCurrency({
    required this.code,
    required this.symbolAr,
    required this.symbolEn,
    required this.nameAr,
    required this.nameEn,
  });

  String symbol(bool isArabic) => isArabic ? symbolAr : symbolEn;
  String name(bool isArabic) => isArabic ? nameAr : nameEn;
}

class AppConstants {
  static const String appNameAr = 'ميقات';
  static const String appNameEn = 'Meqat';
  static const String appTaglineAr = 'إدارة العمال وساعات العمل';
  static const String appTaglineEn = 'Workforce & Time Manager';
  static const String appVersion = '1.0.0';
  static const String guestOwnerId = 'local_guest';

  static const List<AppCurrency> currencies = [
    AppCurrency(
      code: 'YER',
      symbolAr: 'ر.ي',
      symbolEn: 'YER',
      nameAr: 'ريال يمني',
      nameEn: 'Yemeni Rial',
    ),
    AppCurrency(
      code: 'SAR',
      symbolAr: 'ر.س',
      symbolEn: 'SAR',
      nameAr: 'ريال سعودي',
      nameEn: 'Saudi Riyal',
    ),
    AppCurrency(
      code: 'AED',
      symbolAr: 'د.إ',
      symbolEn: 'AED',
      nameAr: 'درهم إماراتي',
      nameEn: 'UAE Dirham',
    ),
    AppCurrency(
      code: 'USD',
      symbolAr: '\$',
      symbolEn: 'USD',
      nameAr: 'دولار أمريكي',
      nameEn: 'US Dollar',
    ),
    AppCurrency(
      code: 'EGP',
      symbolAr: 'ج.م',
      symbolEn: 'EGP',
      nameAr: 'جنيه مصري',
      nameEn: 'Egyptian Pound',
    ),
    AppCurrency(
      code: 'QAR',
      symbolAr: 'ر.ق',
      symbolEn: 'QAR',
      nameAr: 'ريال قطري',
      nameEn: 'Qatari Riyal',
    ),
    AppCurrency(
      code: 'OMR',
      symbolAr: 'ر.ع',
      symbolEn: 'OMR',
      nameAr: 'ريال عماني',
      nameEn: 'Omani Rial',
    ),
    AppCurrency(
      code: 'KWD',
      symbolAr: 'د.ك',
      symbolEn: 'KWD',
      nameAr: 'دينار كويتي',
      nameEn: 'Kuwaiti Dinar',
    ),
    AppCurrency(
      code: 'EUR',
      symbolAr: '€',
      symbolEn: 'EUR',
      nameAr: 'يورو',
      nameEn: 'Euro',
    ),
  ];

  static AppCurrency currencyByCode(String code) {
    return currencies.firstWhere(
      (c) => c.code == code,
      orElse: () => currencies.first,
    );
  }

  static const List<String> dateFormats = [
    'yyyy/MM/dd',
    'dd/MM/yyyy',
    'yyyy-MM-dd',
  ];

  /// Standard Arabic day period labels supported by Meqat.
  static const List<String> timePeriodKeys = [
    'fajr',
    'morning',
    'noon',
    'afternoon',
    'maghrib',
    'isha',
    'night',
  ];
}
