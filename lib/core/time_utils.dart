import 'package:intl/intl.dart';

/// Exact time, Arabic day period, midnight-crossing, and duration utilities.
///
/// All durations are computed using exact integer minutes (never floating-point
/// hours) to guarantee zero rounding errors.
class TimeUtils {
  /// Determines the natural Arabic day period key from hour & minute.
  ///
  /// Keys: 'fajr', 'morning', 'noon', 'afternoon', 'maghrib', 'isha', 'night'.
  static String detectPeriodKey(int hour, int minute) {
    final total = hour * 60 + minute;
    if (total >= 3 * 60 + 30 && total < 5 * 60 + 30) {
      return 'fajr'; // 3:30 AM - 5:29 AM
    }
    if (total >= 5 * 60 + 30 && total < 11 * 60 + 30) {
      return 'morning'; // 5:30 AM - 11:29 AM
    }
    if (total >= 11 * 60 + 30 && total < 15 * 60) {
      return 'noon'; // 11:30 AM - 2:59 PM
    }
    if (total >= 15 * 60 && total < 17 * 60 + 30) {
      return 'afternoon'; // 3:00 PM - 5:29 PM
    }
    if (total >= 17 * 60 + 30 && total < 19 * 60) {
      return 'maghrib'; // 5:30 PM - 6:59 PM
    }
    if (total >= 19 * 60 && total < 21 * 60 + 30) {
      return 'isha'; // 7:00 PM - 9:29 PM
    }
    return 'night'; // 9:30 PM - 3:29 AM
  }

  /// Localized label for a time period key.
  /// Falls back to returning the key itself if the user typed a custom label.
  static String periodLabel(String key, {bool isArabic = true, bool afterMidnight = false}) {
    if (isArabic) {
      switch (key) {
        case 'fajr':
          return 'الفجر';
        case 'morning':
          return 'الصباح';
        case 'noon':
          return 'الظهر';
        case 'afternoon':
          return 'العصر';
        case 'maghrib':
          return 'المغرب';
        case 'isha':
          return 'العشاء';
        case 'night':
          return afterMidnight ? 'ليلاً' : 'ليلاً';
        default:
          return key;
      }
    } else {
      switch (key) {
        case 'fajr':
          return 'Fajr';
        case 'morning':
          return 'Morning';
        case 'noon':
          return 'Noon';
        case 'afternoon':
          return 'Afternoon';
        case 'maghrib':
          return 'Maghrib';
        case 'isha':
          return 'Isha';
        case 'night':
          return 'Night';
        default:
          return key;
      }
    }
  }

  /// Formats a DateTime into 12-hour clock + period, e.g. `4:15 العصر` or `12:30 ليلاً`.
  static String formatTimeWithPeriod(
    DateTime dt, {
    String? periodKey,
    bool isArabic = true,
  }) {
    final hour24 = dt.hour;
    final hour12 = hour24 == 0 ? 12 : (hour24 > 12 ? hour24 - 12 : hour24);
    final min = dt.minute.toString().padLeft(2, '0');
    final key = periodKey ?? detectPeriodKey(dt.hour, dt.minute);
    final pLabel = periodLabel(key, isArabic: isArabic, afterMidnight: hour24 < 4);
    return '$hour12:$min $pLabel';
  }

  /// Formats a DateTime into 12-hour time without period, e.g. `4:15`.
  static String formatClockOnly(DateTime dt) {
    final hour24 = dt.hour;
    final hour12 = hour24 == 0 ? 12 : (hour24 > 12 ? hour24 - 12 : hour24);
    final min = dt.minute.toString().padLeft(2, '0');
    return '$hour12:$min';
  }

  /// Drops seconds/milliseconds so calculations always match the displayed minute.
  static DateTime truncateToMinute(DateTime dt) {
    return DateTime(dt.year, dt.month, dt.day, dt.hour, dt.minute);
  }

  /// Combines a calendar date with hour & minute, automatically advancing
  /// by 1 day if `endMinutes < startMinutes` (crossing midnight).
  static DateTime buildEndDateTime({
    required DateTime workDate,
    required DateTime startDateTime,
    required int endHour,
    required int endMinute,
    bool forceNextDay = false,
  }) {
    final baseStart = DateTime(
      workDate.year,
      workDate.month,
      workDate.day,
      startDateTime.hour,
      startDateTime.minute,
    );
    var candidate = DateTime(
      workDate.year,
      workDate.month,
      workDate.day,
      endHour,
      endMinute,
    );
    if (forceNextDay || candidate.isBefore(baseStart)) {
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }

  /// Exact duration in minutes between start and end (returns 0 if end is null).
  /// Supports shifts crossing midnight (and multi-day shifts).
  static int calculateDurationMinutes(DateTime start, DateTime? end) {
    if (end == null) return 0;
    final s = truncateToMinute(start);
    var e = truncateToMinute(end);
    if (e.isBefore(s)) {
      // Defensive midnight rollover if caller passed same-day clock time.
      e = e.add(const Duration(days: 1));
    }
    final diff = e.difference(s).inMinutes;
    return diff < 0 ? 0 : diff;
  }

  /// Returns true when the shift starts on one calendar day and ends on a later day.
  static bool crossesMidnight(DateTime start, DateTime? end) {
    if (end == null) return false;
    final sDay = DateTime(start.year, start.month, start.day);
    final eDay = DateTime(end.year, end.month, end.day);
    return eDay.isAfter(sDay);
  }

  /// Formats integer minutes as exact Arabic/English hours & minutes.
  /// Example: `495` -> `8 ساعات و15 دقيقة` / `8h 15m`.
  /// Supports negative net minutes clearly (e.g. when deductions exceed work hours).
  static String formatDuration(int totalMinutes, {bool isArabic = true, bool compact = false}) {
    final isNeg = totalMinutes < 0;
    final absMin = totalMinutes.abs();
    final hours = absMin ~/ 60;
    final minutes = absMin % 60;
    final sign = isNeg ? '-' : '';

    if (compact) {
      if (isArabic) {
        if (hours == 0) return '$sign$minutes د';
        if (minutes == 0) return '$sign$hours س';
        return '$sign$hours س $minutes د';
      } else {
        if (hours == 0) return '$sign${minutes}m';
        if (minutes == 0) return '$sign${hours}h';
        return '$sign${hours}h ${minutes}m';
      }
    }

    if (isArabic) {
      if (absMin == 0) return '0 دقيقة';
      final hText = _arabicHoursWord(hours);
      final mText = _arabicMinutesWord(minutes);
      if (hours == 0) return '$sign$mText';
      if (minutes == 0) return '$sign$hText';
      return '$sign$hText و$mText';
    } else {
      if (absMin == 0) return '0 min';
      final hText = hours == 1 ? '1 hour' : '$hours hours';
      final mText = minutes == 1 ? '1 min' : '$minutes min';
      if (hours == 0) return '$sign$mText';
      if (minutes == 0) return '$sign$hText';
      return '$sign$hText $mText';
    }
  }

  static String _arabicHoursWord(int h) {
    if (h == 1) return 'ساعة واحدة';
    if (h == 2) return 'ساعتان';
    if (h >= 3 && h <= 10) return '$h ساعات';
    return '$h ساعة';
  }

  static String _arabicMinutesWord(int m) {
    if (m == 1) return 'دقيقة واحدة';
    if (m == 2) return 'دقيقتان';
    if (m >= 3 && m <= 10) return '$m دقائق';
    return '$m دقيقة';
  }

  /// Localized weekday name, e.g. `يوم الاثنين` / `Monday`.
  static String weekdayLabel(DateTime date, {bool isArabic = true}) {
    if (isArabic) {
      const names = [
        'يوم الاثنين',
        'يوم الثلاثاء',
        'يوم الأربعاء',
        'يوم الخميس',
        'يوم الجمعة',
        'يوم السبت',
        'يوم الأحد',
      ];
      return names[date.weekday - 1];
    } else {
      return DateFormat('EEEE', 'en').format(date);
    }
  }

  /// Formats date according to user preference (using Western numerals for clarity).
  static String formatDate(DateTime date, {String pattern = 'yyyy/MM/dd'}) {
    final normalized = pattern == 'dd/MM/yyyy'
        ? '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}'
        : pattern == 'yyyy-MM-dd'
            ? '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}'
            : '${date.year}/${date.month}/${date.day}';
    return normalized;
  }

  /// Stable ISO calendar key `YYYY-MM-DD` used for SQLite filtering and day counting.
  static String dateKey(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  static DateTime parseDateKey(String key) {
    final parts = key.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }
}
