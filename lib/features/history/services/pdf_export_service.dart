import 'package:flutter/material.dart' show DateTimeRange;
import 'package:flutter/services.dart';
import 'package:kinyayang/features/history/domain/models/dose_record.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

// ── Colors (mirrored from AppColors for PDF) ──────────────────

const _green = PdfColor.fromInt(0xFF2E7D32);
const _lightGreen = PdfColor.fromInt(0xFF4CAF50);
const _red = PdfColor.fromInt(0xFFEF5350);
const _amber = PdfColor.fromInt(0xFFFF9800);
const _grey50 = PdfColor.fromInt(0xFFF5F7F5);
const _grey200 = PdfColor.fromInt(0xFFE5E7EB);
const _textPrimary = PdfColor.fromInt(0xFF1A1A2E);
const _textSecondary = PdfColor.fromInt(0xFF6B7280);

class PdfExportService {
  // ── Public entry point ────────────────────────────────────────

  static Future<void> share({
    required List<DoseRecord> records,
    required String patientName,
    required DateTimeRange dateRange,
  }) async {
    final bytes = await _build(records, patientName, dateRange);
    await Printing.sharePdf(
      bytes: bytes,
      filename:
          'kinyayang_${DoseRecord.formatDateShort(dateRange.start).replaceAll(' ', '_')}.pdf',
    );
  }

  // ── Build document ────────────────────────────────────────────

  static Future<Uint8List> _build(
    List<DoseRecord> records,
    String patientName,
    DateTimeRange dateRange,
  ) async {
    final doc = pw.Document(compress: true);

    // Load Sarabun TTF from assets when available; fall back to Helvetica.
    // To enable Thai text: add Sarabun-Regular.ttf + Sarabun-Bold.ttf
    // to assets/fonts/ (download from fonts.google.com).
    final baseFont = await _tryLoadFont('assets/fonts/Sarabun-Regular.ttf') ??
        pw.Font.helvetica();
    final boldFont = await _tryLoadFont('assets/fonts/Sarabun-Bold.ttf') ??
        pw.Font.helveticaBold();

    final theme = pw.ThemeData.withFont(base: baseFont, bold: boldFont);

    final stats = _computeStats(records);

    doc.addPage(
      pw.MultiPage(
        theme: theme,
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        header: (_) => _buildPageHeader(patientName, dateRange),
        footer: _buildPageFooter,
        build: (context) => [
          pw.SizedBox(height: 16),
          _buildSummarySection(stats),
          pw.SizedBox(height: 20),
          _buildMedicineTable(records, stats),
          pw.SizedBox(height: 20),
          _buildDetailedLog(records),
        ],
      ),
    );

    return doc.save();
  }

  // ── Font loader ───────────────────────────────────────────────

  static Future<pw.Font?> _tryLoadFont(String asset) async {
    try {
      final data = await rootBundle.load(asset);
      return pw.Font.ttf(data);
    } catch (_) {
      return null;
    }
  }

  // ── Page header ───────────────────────────────────────────────

  static pw.Widget _buildPageHeader(
      String patientName, DateTimeRange range) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'รายงานการรับประทานยา',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: _green,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    'Kinyayang — Medicine Adherence Report',
                    style: pw.TextStyle(
                        fontSize: 10, color: _textSecondary),
                  ),
                ],
              ),
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                _labelValue(
                  'ผู้ป่วย',
                  patientName,
                ),
                pw.SizedBox(height: 2),
                _labelValue(
                  'ช่วงเวลา',
                  '${DoseRecord.formatDateShort(range.start)} – ${DoseRecord.formatDateShort(range.end)}',
                ),
                pw.SizedBox(height: 2),
                _labelValue(
                  'สร้างเมื่อ',
                  DoseRecord.formatDateShort(DateTime.now()),
                ),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Divider(color: _green, thickness: 1.5),
      ],
    );
  }

  // ── Page footer ───────────────────────────────────────────────

  static pw.Widget _buildPageFooter(pw.Context context) {
    return pw.Container(
      decoration:
          const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: _grey200))),
      padding: const pw.EdgeInsets.only(top: 6),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'สร้างโดย Kinyayang',
            style: pw.TextStyle(fontSize: 8, color: _textSecondary),
          ),
          pw.Text(
            'หน้า ${context.pageNumber} / ${context.pagesCount}',
            style: pw.TextStyle(fontSize: 8, color: _textSecondary),
          ),
        ],
      ),
    );
  }

  // ── Summary section ───────────────────────────────────────────

  static pw.Widget _buildSummarySection(Map<String, int> stats) {
    final total = stats['total']!;
    final taken = stats['taken']!;
    final missed = stats['missed']!;
    final pct = total == 0 ? 0 : ((taken / total) * 100).round();

    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: _grey50,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: _grey200),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'สรุปการปฏิบัติตาม',
            style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: _textPrimary),
          ),
          pw.SizedBox(height: 10),
          pw.Row(
            children: [
              _summaryBox('รวมทั้งหมด', '$total ครั้ง', _textSecondary),
              pw.SizedBox(width: 8),
              _summaryBox('รับประทานแล้ว', '$taken ครั้ง', _lightGreen),
              pw.SizedBox(width: 8),
              _summaryBox('ลืมรับประทาน', '$missed ครั้ง', _red),
              pw.SizedBox(width: 8),
              _summaryBox('อัตราปฏิบัติตาม', '$pct%', _green),
            ],
          ),
        ],
      ),
    );
  }

  // ── Per-medicine table ────────────────────────────────────────

  static pw.Widget _buildMedicineTable(
      List<DoseRecord> records, Map<String, int> _) {
    final byMed = <String, _MedStat>{};
    for (final r in records) {
      byMed.putIfAbsent(r.medicineName, () => _MedStat(r.medicineName, r.dosage));
      if (r.status == RecordStatus.taken) {
        byMed[r.medicineName]!.taken++;
      } else {
        byMed[r.medicineName]!.missed++;
      }
    }
    final rows = byMed.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'การปฏิบัติตามแต่ละยา',
          style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: _textPrimary),
        ),
        pw.SizedBox(height: 8),
        pw.Table(
          border: pw.TableBorder.all(color: _grey200, width: 0.5),
          columnWidths: const {
            0: pw.FlexColumnWidth(3),
            1: pw.FlexColumnWidth(1.5),
            2: pw.FlexColumnWidth(1),
            3: pw.FlexColumnWidth(1),
            4: pw.FlexColumnWidth(1),
          },
          children: [
            // Header row
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: _green),
              children: [
                _thCell('ชื่อยา'),
                _thCell('ขนาด'),
                _thCell('รับประทาน'),
                _thCell('ลืม'),
                _thCell('%'),
              ],
            ),
            ...rows.map((s) {
              final pct = s.total == 0
                  ? 0
                  : ((s.taken / s.total) * 100).round();
              final pctColor = pct >= 80 ? _lightGreen : pct >= 60 ? _amber : _red;
              return pw.TableRow(children: [
                _tdCell(s.name),
                _tdCell(s.dosage),
                _tdCell('${s.taken}'),
                _tdCell('${s.missed}'),
                _tdCell('$pct%', color: pctColor),
              ]);
            }),
          ],
        ),
      ],
    );
  }

  // ── Detailed log ──────────────────────────────────────────────

  static pw.Widget _buildDetailedLog(List<DoseRecord> records) {
    // Group by date (newest first)
    final byDate = <String, List<DoseRecord>>{};
    for (final r in records) {
      byDate.putIfAbsent(r.dateKey, () => []).add(r);
    }
    final sortedDates = byDate.keys.toList()..sort((a, b) => b.compareTo(a));

    final widgets = <pw.Widget>[
      pw.Text(
        'ประวัติการรับประทานยาโดยละเอียด',
        style: pw.TextStyle(
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
            color: _textPrimary),
      ),
      pw.SizedBox(height: 8),
    ];

    for (final dateKey in sortedDates) {
      final date = DateTime.parse(dateKey);
      final dayRecords = byDate[dateKey]!;

      widgets.add(
        pw.Container(
          margin: const pw.EdgeInsets.only(top: 10, bottom: 4),
          child: pw.Text(
            DoseRecord.formatDate(date),
            style: pw.TextStyle(
                fontSize: 11,
                fontWeight: pw.FontWeight.bold,
                color: _textSecondary),
          ),
        ),
      );

      widgets.add(
        pw.Table(
          border: pw.TableBorder.all(color: _grey200, width: 0.5),
          columnWidths: const {
            0: pw.FlexColumnWidth(2.5),
            1: pw.FlexColumnWidth(1.5),
            2: pw.FlexColumnWidth(1.5),
            3: pw.FlexColumnWidth(1),
          },
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: _grey50),
              children: [
                _thSmallCell('ชื่อยา'),
                _thSmallCell('มื้ออาหาร'),
                _thSmallCell('สถานะ'),
                _thSmallCell('เวลา'),
              ],
            ),
            ...dayRecords.map((r) => pw.TableRow(children: [
                  _tdSmallCell('${r.medicineName} ${r.dosage}'),
                  _tdSmallCell(r.mealLabel),
                  _tdSmallCell(
                    _statusThai(r.status),
                    color: _statusPdfColor(r.status),
                  ),
                  _tdSmallCell(r.formattedTakenTime),
                ])),
          ],
        ),
      );
    }

    return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: widgets);
  }

  // ── Helpers ───────────────────────────────────────────────────

  static Map<String, int> _computeStats(List<DoseRecord> records) {
    return {
      'total': records.length,
      'taken': records.where((r) => r.status == RecordStatus.taken).length,
      'missed': records.where((r) => r.status == RecordStatus.missed).length,
      'snoozed': records.where((r) => r.status == RecordStatus.snoozed).length,
    };
  }

  static String _statusThai(RecordStatus s) {
    switch (s) {
      case RecordStatus.taken:
        return 'รับประทานแล้ว';
      case RecordStatus.missed:
        return 'ลืมรับประทาน';
      case RecordStatus.snoozed:
        return 'เลื่อนเวลา';
    }
  }

  static PdfColor _statusPdfColor(RecordStatus s) {
    switch (s) {
      case RecordStatus.taken:
        return _lightGreen;
      case RecordStatus.missed:
        return _red;
      case RecordStatus.snoozed:
        return _amber;
    }
  }

  // ── Cell builders ─────────────────────────────────────────────

  static pw.Widget _labelValue(String label, String value) {
    return pw.Row(children: [
      pw.Text('$label: ',
          style: pw.TextStyle(fontSize: 9, color: _textSecondary)),
      pw.Text(value,
          style: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
              color: _textPrimary)),
    ]);
  }

  static pw.Widget _summaryBox(String label, String value, PdfColor color) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          color: PdfColor(
              color.red, color.green, color.blue, 0.08),
          borderRadius: pw.BorderRadius.circular(6),
          border: pw.Border.all(
              color: PdfColor(color.red, color.green, color.blue, 0.3)),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(value,
                style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: color)),
            pw.SizedBox(height: 2),
            pw.Text(label,
                style: pw.TextStyle(fontSize: 9, color: _textSecondary)),
          ],
        ),
      ),
    );
  }

  static pw.Widget _thCell(String text) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: pw.Text(text,
            style: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white)),
      );

  static pw.Widget _tdCell(String text, {PdfColor? color}) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: pw.Text(text,
            style: pw.TextStyle(
                fontSize: 10, color: color ?? _textPrimary)),
      );

  static pw.Widget _thSmallCell(String text) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: pw.Text(text,
            style: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: _textSecondary)),
      );

  static pw.Widget _tdSmallCell(String text, {PdfColor? color}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: pw.Text(text,
            style: pw.TextStyle(
                fontSize: 9, color: color ?? _textPrimary)),
      );
}

// ── Internal stat model ───────────────────────────────────────

class _MedStat {
  final String name;
  final String dosage;
  int taken = 0;
  int missed = 0;

  _MedStat(this.name, this.dosage);

  int get total => taken + missed;
}

