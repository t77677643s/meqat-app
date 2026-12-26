import 'package:flutter/material.dart';

class AppSettings {
  final String languageCode; // 'ar' or 'en'
  final ThemeMode themeMode;
  final String currencyCode;
  final String dateFormat;
  final double defaultHourlyRate;
  final DateTime? lastSyncAt;
  final bool hasCompletedAuthChoice;
  final bool isGuestSession;

  const AppSettings({
    this.languageCode = 'ar',
    this.themeMode = ThemeMode.system,
    this.currencyCode = 'YER',
    this.dateFormat = 'yyyy/MM/dd',
    this.defaultHourlyRate = 0,
    this.lastSyncAt,
    this.hasCompletedAuthChoice = false,
    this.isGuestSession = true,
  });

  bool get isArabic => languageCode == 'ar';

  AppSettings copyWith({
    String? languageCode,
    ThemeMode? themeMode,
    String? currencyCode,
    String? dateFormat,
    double? defaultHourlyRate,
    DateTime? lastSyncAt,
    bool clearLastSyncAt = false,
    bool? hasCompletedAuthChoice,
    bool? isGuestSession,
  }) {
    return AppSettings(
      languageCode: languageCode ?? this.languageCode,
      themeMode: themeMode ?? this.themeMode,
      currencyCode: currencyCode ?? this.currencyCode,
      dateFormat: dateFormat ?? this.dateFormat,
      defaultHourlyRate: defaultHourlyRate ?? this.defaultHourlyRate,
      lastSyncAt: clearLastSyncAt ? null : (lastSyncAt ?? this.lastSyncAt),
      hasCompletedAuthChoice:
          hasCompletedAuthChoice ?? this.hasCompletedAuthChoice,
      isGuestSession: isGuestSession ?? this.isGuestSession,
    );
  }
}
