import 'dart:convert';
import 'dart:io';

import 'package:excel/excel.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../core/constants.dart';
import '../core/time_utils.dart';
import '../models/report_summary.dart';
import '../models/worker.dart';

class ExportService {
  ExportService._();
  static final ExportService instance = ExportService._();

  Future<pw.Document> buildPdfReport({
    required ReportSummary summary,
    required String title,
    required String dateRangeLabel,
    required bool isArabic,
    required String dateFormat,
    required String currencyCode,
    double fallbackHourlyRate = 0,
  }) async {
    final regularData =
        await rootBundle.load('assets/fonts/IBMPlexSansArabic-Regular.ttf');
    final boldData =
        await rootBundle.load('assets/fonts/IBMPlexSansArabic-Bold.ttf');
    final iconBytes =
        await rootBundle.load('assets/images/meqat_icon.png');

    final regularFont = pw.Font.ttf(regularData);
    final boldFont = pw.Font.ttf(boldData);
    final logoImage = pw.MemoryImage(iconBytes.buffer.asUint8List());
    final currency = AppConstants.currencyByCode(currencyCode);

    final workerById = <String, Worker>{
      for (final ws in summary.workerSummaries) ws.worker.id: ws.worker,
    };

    final brandColor = PdfColor.fromHex('#0D6E6E');
    final accentColor = PdfColor.fromHex('#E0A22E');
    final dangerColor = PdfColor.fromHex('#D94A4A');
    final surfaceAlt = PdfColor.fromHex('#F1F6F6');
    final borderColor = PdfColor.fromHex('#D5E0E2');

    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(
        base: regularFont,
        bold: boldFont,
      ),
    );

    final dir = isArabic ? pw.TextDirection.rtl : pw.TextDirection.ltr;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        textDirection: dir,
        header: (ctx) => pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 12),
          margin: const pw.EdgeInsets.only(bottom: 14),
          decoration: pw.BoxDecoration(
            border: pw.Border(
              bottom: pw.BorderSide(color: brandColor, width: 2),
            ),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Row(
                children: [
                  pw.ClipRRect(
                    horizontalRadius: 8,
                    verticalRadius: 8,
                    child: pw.Image(logoImage, width: 38, height: 38),
                  ),
                  pw.SizedBox(width: 10),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        isArabic
                            ? '${AppConstants.appNameAr} | ${AppConstants.appNameEn}'
                            : AppConstants.appNameEn,
                        style: pw.TextStyle(
                          font: boldFont,
                          fontSize: 16,
                          color: brandColor,
                        ),
                      ),
                      pw.Text(
                        title,
                        style: pw.TextStyle(
                          font: regularFont,
                          fontSize: 11,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    dateRangeLabel,
                    style: pw.TextStyle(font: boldFont, fontSize: 10),
                  ),
                  pw.Text(
                    '${isArabic ? "تاريخ الإصدار" : "Generated"}: ${TimeUtils.formatDate(DateTime.now(), pattern: dateFormat)}',
                    style: pw.TextStyle(
                      font: regularFont,
                      fontSize: 8.5,
                      color: PdfColors.grey600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        footer: (ctx) => pw.Container(
          padding: const pw.EdgeInsets.only(top: 8),
          decoration: pw.BoxDecoration(
            border: pw.Border(
              top: pw.BorderSide(color: borderColor, width: 0.8),
            ),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                isArabic
                    ? 'تم الإنشاء بواسطة تطبيق ميقات لإدارة العمال'
                    : 'Generated by Meqat Workforce Manager',
                style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
              ),
              pw.Text(
                '${ctx.pageNumber} / ${ctx.pagesCount}',
                style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
              ),
            ],
          ),
        ),
        build: (ctx) => [
          // KPI Summary strip
          pw.Row(
            children: [
              _pdfKpi(
                isArabic ? 'عدد العمال' : 'Workers',
                '${summary.totalWorkers}',
                brandColor,
                surfaceAlt,
                borderColor,
                boldFont,
              ),
              pw.SizedBox(width: 8),
              _pdfKpi(
                isArabic ? 'إجمالي العمل' : 'Gross Time',
                TimeUtils.formatDuration(summary.totalWorkMinutes, isArabic: isArabic),
                brandColor,
                surfaceAlt,
                borderColor,
                boldFont,
              ),
              pw.SizedBox(width: 8),
              _pdfKpi(
                isArabic ? 'الخصومات' : 'Deductions',
                TimeUtils.formatDuration(summary.totalDeductionMinutes, isArabic: isArabic),
                dangerColor,
                surfaceAlt,
                borderColor,
                boldFont,
              ),
              pw.SizedBox(width: 8),
              _pdfKpi(
                isArabic ? 'صافي العمل' : 'Net Time',
                TimeUtils.formatDuration(summary.netMinutes, isArabic: isArabic),
                accentColor,
                surfaceAlt,
                borderColor,
                boldFont,
              ),
            ],
          ),
          pw.SizedBox(height: 16),

          // Workers Summary Table
          pw.Text(
            isArabic ? 'ملخص العمال' : 'Workers Summary',
            style: pw.TextStyle(font: boldFont, fontSize: 12, color: brandColor),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: isArabic
                ? [
                    'المبلغ التقديري',
                    'صافي العمل',
                    'الخصومات',
                    'إجمالي العمل',
                    'أيام العمل',
                    'اسم العامل',
                  ]
                : [
                    'Worker',
                    'Days',
                    'Gross Time',
                    'Deductions',
                    'Net Time',
                    'Est. Pay',
                  ],
            data: summary.workerSummaries.map((ws) {
              final pay = ws.estimatedEarnings(fallbackHourlyRate);
              final payText = pay > 0
                  ? '${pay.toStringAsFixed(0)} ${currency.symbol(isArabic)}'
                  : '-';
              if (isArabic) {
                return [
                  payText,
                  TimeUtils.formatDuration(ws.netMinutes, isArabic: true),
                  TimeUtils.formatDuration(ws.totalDeductionMinutes, isArabic: true),
                  TimeUtils.formatDuration(ws.totalWorkMinutes, isArabic: true),
                  '${ws.workDays}',
                  ws.worker.name,
                ];
              }
              return [
                ws.worker.name,
                '${ws.workDays}',
                TimeUtils.formatDuration(ws.totalWorkMinutes, isArabic: false),
                TimeUtils.formatDuration(ws.totalDeductionMinutes, isArabic: false),
                TimeUtils.formatDuration(ws.netMinutes, isArabic: false),
                payText,
              ];
            }).toList(),
            headerStyle: pw.TextStyle(
              font: boldFont,
              fontSize: 9,
              color: PdfColors.white,
            ),
            headerDecoration: pw.BoxDecoration(color: brandColor),
            cellStyle: pw.TextStyle(font: regularFont, fontSize: 8.5),
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            oddRowDecoration: pw.BoxDecoration(color: surfaceAlt),
            border: pw.TableBorder.all(color: borderColor, width: 0.5),
            cellAlignment: pw.Alignment.center,
          ),
          pw.SizedBox(height: 18),

          // Detailed Work Logs
          if (summary.logs.isNotEmpty) ...[
            pw.Text(
              isArabic ? 'تفاصيل سجلات العمل' : 'Detailed Work Logs',
              style: pw.TextStyle(font: boldFont, fontSize: 12, color: brandColor),
            ),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              headers: isArabic
                  ? ['المدة', 'المكان والمهمة', 'إلى', 'من', 'التاريخ', 'العامل']
                  : ['Worker', 'Date', 'From', 'To', 'Location / Task', 'Duration'],
              data: summary.logs.map((log) {
                final wName = workerById[log.workerId]?.name ?? '-';
                final dText =
                    '${TimeUtils.weekdayLabel(log.workDateAsDateTime, isArabic: isArabic)}\n${TimeUtils.formatDate(log.workDateAsDateTime, pattern: dateFormat)}';
                final fromText = TimeUtils.formatTimeWithPeriod(
                  log.startDateTime,
                  periodKey: log.startPeriod,
                  isArabic: isArabic,
                );
                final toText = log.endDateTime != null
                    ? TimeUtils.formatTimeWithPeriod(
                        log.endDateTime!,
                        periodKey: log.endPeriod,
                        isArabic: isArabic,
                      )
                    : (isArabic ? 'قيد العمل' : 'In progress');
                final place = [log.location, log.taskDescription]
                    .where((s) => s.trim().isNotEmpty)
                    .join(' - ');
                final dur = log.isActiveShift
                    ? (isArabic ? 'مفتوح' : 'Open')
                    : TimeUtils.formatDuration(log.durationMinutes, isArabic: isArabic);
                if (isArabic) {
                  return [dur, place.isEmpty ? '-' : place, toText, fromText, dText, wName];
                }
                return [wName, dText, fromText, toText, place.isEmpty ? '-' : place, dur];
              }).toList(),
              headerStyle: pw.TextStyle(
                font: boldFont,
                fontSize: 8.5,
                color: PdfColors.white,
              ),
              headerDecoration: pw.BoxDecoration(color: brandColor),
              cellStyle: pw.TextStyle(font: regularFont, fontSize: 8),
              cellPadding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              oddRowDecoration: pw.BoxDecoration(color: surfaceAlt),
              border: pw.TableBorder.all(color: borderColor, width: 0.5),
              cellAlignment: pw.Alignment.center,
            ),
            pw.SizedBox(height: 16),
          ],

          // Deductions
          if (summary.deductions.isNotEmpty) ...[
            pw.Text(
              isArabic ? 'تفاصيل الخصومات' : 'Deductions Details',
              style: pw.TextStyle(font: boldFont, fontSize: 12, color: dangerColor),
            ),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              headers: isArabic
                  ? ['ملاحظات', 'السبب', 'المدة', 'التاريخ', 'العامل']
                  : ['Worker', 'Date', 'Duration', 'Reason', 'Notes'],
              data: summary.deductions.map((d) {
                final wName = workerById[d.workerId]?.name ?? '-';
                final dText = TimeUtils.formatDate(d.dateAsDateTime, pattern: dateFormat);
                final dur = TimeUtils.formatDuration(d.durationMinutes, isArabic: isArabic);
                if (isArabic) {
                  return [d.notes ?? '-', d.reason.isEmpty ? '-' : d.reason, dur, dText, wName];
                }
                return [wName, dText, dur, d.reason.isEmpty ? '-' : d.reason, d.notes ?? '-'];
              }).toList(),
              headerStyle: pw.TextStyle(
                font: boldFont,
                fontSize: 8.5,
                color: PdfColors.white,
              ),
              headerDecoration: pw.BoxDecoration(color: dangerColor),
              cellStyle: pw.TextStyle(font: regularFont, fontSize: 8),
              cellPadding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              oddRowDecoration: pw.BoxDecoration(color: PdfColor.fromHex('#FDF2F2')),
              border: pw.TableBorder.all(color: borderColor, width: 0.5),
              cellAlignment: pw.Alignment.center,
            ),
          ],
        ],
      ),
    );

    return pdf;
  }

  pw.Widget _pdfKpi(
    String label,
    String value,
    PdfColor color,
    PdfColor bg,
    PdfColor border,
    pw.Font boldFont,
  ) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: pw.BoxDecoration(
          color: bg,
          borderRadius: pw.BorderRadius.circular(8),
          border: pw.Border.all(color: border, width: 0.7),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Text(
              label,
              style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
            ),
            pw.SizedBox(height: 3),
            pw.Text(
              value,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(font: boldFont, fontSize: 9.5, color: color),
            ),
          ],
        ),
      ),
    );
  }

  Future<File> savePdfAndShare({
    required ReportSummary summary,
    required String title,
    required String dateRangeLabel,
    required bool isArabic,
    required String dateFormat,
    required String currencyCode,
    double fallbackHourlyRate = 0,
    bool shareNow = true,
  }) async {
    final doc = await buildPdfReport(
      summary: summary,
      title: title,
      dateRangeLabel: dateRangeLabel,
      isArabic: isArabic,
      dateFormat: dateFormat,
      currencyCode: currencyCode,
      fallbackHourlyRate: fallbackHourlyRate,
    );
    final bytes = await doc.save();
    final dir = await getTemporaryDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final file = File(p.join(dir.path, 'meqat_report_$stamp.pdf'));
    await file.writeAsBytes(bytes, flush: true);

    if (shareNow) {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/pdf')],
          subject: title,
          text: '$title — $dateRangeLabel',
        ),
      );
    }
    return file;
  }

  Future<void> printPdf({
    required ReportSummary summary,
    required String title,
    required String dateRangeLabel,
    required bool isArabic,
    required String dateFormat,
    required String currencyCode,
    double fallbackHourlyRate = 0,
  }) async {
    final doc = await buildPdfReport(
      summary: summary,
      title: title,
      dateRangeLabel: dateRangeLabel,
      isArabic: isArabic,
      dateFormat: dateFormat,
      currencyCode: currencyCode,
      fallbackHourlyRate: fallbackHourlyRate,
    );
    await Printing.layoutPdf(
      name: 'meqat_report.pdf',
      onLayout: (_) async => doc.save(),
    );
  }

  Future<File> exportExcelAndShare({
    required ReportSummary summary,
    required String title,
    required String dateRangeLabel,
    required bool isArabic,
    required String dateFormat,
    required String currencyCode,
    double fallbackHourlyRate = 0,
    bool shareNow = true,
  }) async {
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet() ?? 'Sheet1';
    final summarySheetName = isArabic ? 'ملخص العمال' : 'Workers Summary';
    excel.rename(defaultSheet, summarySheetName);
    final summarySheet = excel[summarySheetName];
    final currency = AppConstants.currencyByCode(currencyCode);

    final workerById = <String, Worker>{
      for (final ws in summary.workerSummaries) ws.worker.id: ws.worker,
    };

    summarySheet.appendRow([
      TextCellValue(isArabic ? 'اسم العامل' : 'Worker Name'),
      TextCellValue(isArabic ? 'أيام العمل' : 'Work Days'),
      TextCellValue(isArabic ? 'إجمالي الدقائق' : 'Gross Minutes'),
      TextCellValue(isArabic ? 'إجمالي العمل' : 'Gross Duration'),
      TextCellValue(isArabic ? 'دقائق الخصم' : 'Deduction Minutes'),
      TextCellValue(isArabic ? 'إجمالي الخصومات' : 'Deductions'),
      TextCellValue(isArabic ? 'صافي الدقائق' : 'Net Minutes'),
      TextCellValue(isArabic ? 'صافي العمل' : 'Net Duration'),
      TextCellValue(
        isArabic
            ? 'المبلغ التقديري (${currency.symbol(true)})'
            : 'Est. Earnings (${currency.code})',
      ),
    ]);

    for (final ws in summary.workerSummaries) {
      summarySheet.appendRow([
        TextCellValue(ws.worker.name),
        IntCellValue(ws.workDays),
        IntCellValue(ws.totalWorkMinutes),
        TextCellValue(TimeUtils.formatDuration(ws.totalWorkMinutes, isArabic: isArabic)),
        IntCellValue(ws.totalDeductionMinutes),
        TextCellValue(TimeUtils.formatDuration(ws.totalDeductionMinutes, isArabic: isArabic)),
        IntCellValue(ws.netMinutes),
        TextCellValue(TimeUtils.formatDuration(ws.netMinutes, isArabic: isArabic)),
        DoubleCellValue(double.parse(ws.estimatedEarnings(fallbackHourlyRate).toStringAsFixed(2))),
      ]);
    }

    // Work Logs sheet
    final logsSheet = excel[isArabic ? 'سجلات العمل' : 'Work Logs'];
    logsSheet.appendRow([
      TextCellValue(isArabic ? 'العامل' : 'Worker'),
      TextCellValue(isArabic ? 'اليوم' : 'Weekday'),
      TextCellValue(isArabic ? 'التاريخ' : 'Date'),
      TextCellValue(isArabic ? 'وقت البداية' : 'Start Time'),
      TextCellValue(isArabic ? 'وقت النهاية' : 'End Time'),
      TextCellValue(isArabic ? 'المدة بالدقائق' : 'Minutes'),
      TextCellValue(isArabic ? 'المدة' : 'Duration'),
      TextCellValue(isArabic ? 'مكان العمل' : 'Location'),
      TextCellValue(isArabic ? 'وصف المهمة' : 'Task'),
      TextCellValue(isArabic ? 'ملاحظات' : 'Notes'),
    ]);

    for (final log in summary.logs) {
      logsSheet.appendRow([
        TextCellValue(workerById[log.workerId]?.name ?? '-'),
        TextCellValue(TimeUtils.weekdayLabel(log.workDateAsDateTime, isArabic: isArabic)),
        TextCellValue(TimeUtils.formatDate(log.workDateAsDateTime, pattern: dateFormat)),
        TextCellValue(TimeUtils.formatTimeWithPeriod(log.startDateTime, periodKey: log.startPeriod, isArabic: isArabic)),
        TextCellValue(log.endDateTime != null
            ? TimeUtils.formatTimeWithPeriod(log.endDateTime!, periodKey: log.endPeriod, isArabic: isArabic)
            : (isArabic ? 'لم يُسجّل الخروج' : 'Open')),
        IntCellValue(log.durationMinutes),
        TextCellValue(log.isActiveShift
            ? (isArabic ? 'مفتوح' : 'Open')
            : TimeUtils.formatDuration(log.durationMinutes, isArabic: isArabic)),
        TextCellValue(log.location),
        TextCellValue(log.taskDescription),
        TextCellValue(log.notes ?? ''),
      ]);
    }

    // Deductions sheet
    final dedsSheet = excel[isArabic ? 'الخصومات' : 'Deductions'];
    dedsSheet.appendRow([
      TextCellValue(isArabic ? 'العامل' : 'Worker'),
      TextCellValue(isArabic ? 'التاريخ' : 'Date'),
      TextCellValue(isArabic ? 'الدقائق' : 'Minutes'),
      TextCellValue(isArabic ? 'المدة' : 'Duration'),
      TextCellValue(isArabic ? 'السبب' : 'Reason'),
      TextCellValue(isArabic ? 'ملاحظات' : 'Notes'),
    ]);

    for (final d in summary.deductions) {
      dedsSheet.appendRow([
        TextCellValue(workerById[d.workerId]?.name ?? '-'),
        TextCellValue(TimeUtils.formatDate(d.dateAsDateTime, pattern: dateFormat)),
        IntCellValue(d.durationMinutes),
        TextCellValue(TimeUtils.formatDuration(d.durationMinutes, isArabic: isArabic)),
        TextCellValue(d.reason),
        TextCellValue(d.notes ?? ''),
      ]);
    }

    final encoded = excel.encode();
    if (encoded == null) {
      throw StateError('Failed to encode Excel workbook');
    }

    final dir = await getTemporaryDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final file = File(p.join(dir.path, 'meqat_report_$stamp.xlsx'));
    await file.writeAsBytes(encoded, flush: true);

    if (shareNow) {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile(
              file.path,
              mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            ),
          ],
          subject: title,
          text: '$title — $dateRangeLabel',
        ),
      );
    }
    return file;
  }

  Future<File> exportJsonBackup(Map<String, dynamic> data, {bool shareNow = true}) async {
    final dir = await getTemporaryDirectory();
    final stamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
    final file = File(p.join(dir.path, 'meqat_backup_$stamp.json'));
    final jsonText = const JsonEncoder.withIndent('  ').convert(data);
    await file.writeAsString(jsonText, flush: true);

    if (shareNow) {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/json')],
          subject: 'Meqat Backup',
          text: 'Meqat Backup ($stamp)',
        ),
      );
    }
    return file;
  }
}
