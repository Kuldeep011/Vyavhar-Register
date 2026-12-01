import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../data/database/app_database.dart';
import '../../data/models/summary_models.dart';
import '../../l10n/app_localizations.dart';
import '../constants/app_constants.dart';
import '../utils/formatters.dart';

/// Generates PDF (with bundled Noto Sans Devanagari) and UTF-8 BOM CSV exports
/// and shares them via the Android share sheet.
class ExportService {
  ExportService._();

  static Future<pw.ThemeData> _loadPdfTheme() async {
    final regularData =
        await rootBundle.load('assets/fonts/NotoSansDevanagari-Regular.ttf');
    final boldData =
        await rootBundle.load('assets/fonts/NotoSansDevanagari-Bold.ttf');
    final regular = pw.Font.ttf(regularData);
    final bold = pw.Font.ttf(boldData);
    return pw.ThemeData.withFont(base: regular, bold: bold);
  }

  static Future<void> exportEventPdf({
    required EventRow event,
    required EventTotals totals,
    required List<EntryRow> entries,
    required AppLocalizations l10n,
    required String localeCode,
  }) async {
    final theme = await _loadPdfTheme();
    final pdf = pw.Document(theme: theme);

    final received = entries
        .where((e) => e.direction == AppConstants.dirReceived)
        .toList();
    final given =
        entries.where((e) => e.direction == AppConstants.dirGiven).toList();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  '${l10n.appTitle} — ${event.title}',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  '${Formatters.eventTypeLabel(l10n, event.eventType)} • ${Formatters.date(event.eventDate, localeCode)}'
                  '${event.place != null ? ' • ${event.place}' : ''}',
                  style: const pw.TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey400),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
              children: [
                _summaryCell(
                  '${l10n.receivedLabel} (${totals.receivedCount})',
                  Formatters.currency(totals.totalReceivedCash),
                ),
                _summaryCell(
                  '${l10n.givenLabel} (${totals.givenCount})',
                  Formatters.currency(totals.totalGivenCash),
                ),
                _summaryCell(
                  l10n.netBalance,
                  Formatters.currency(totals.netBalance),
                ),
              ],
            ),
          ),
          if (received.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            pw.Text(
              '${l10n.receivedLabel} (${received.length})',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            _entriesTable(received, l10n, localeCode),
          ],
          if (given.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            pw.Text(
              '${l10n.givenLabel} (${given.length})',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            _entriesTable(given, l10n, localeCode),
          ],
        ],
      ),
    );

    final bytes = await pdf.save();
    await _shareBytes(
      bytes,
      'vyavhar_${_safeFileName(event.title)}.pdf',
      'application/pdf',
    );
  }

  static Future<void> exportFullRegisterPdf({
    required List<PersonHistoryItem> items,
    required AppLocalizations l10n,
    required String localeCode,
  }) async {
    final theme = await _loadPdfTheme();
    final pdf = pw.Document(theme: theme);

    double totalRec = 0;
    double totalGiv = 0;
    for (final item in items) {
      if (item.entry.direction == AppConstants.dirReceived) {
        totalRec += item.entry.amount;
      } else {
        totalGiv += item.entry.amount;
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              '${l10n.appTitle} — ${l10n.exportFullRegister}',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            '${l10n.receivedLabel}: ${Formatters.currency(totalRec)}  |  '
            '${l10n.givenLabel}: ${Formatters.currency(totalGiv)}  |  '
            '${l10n.netBalance}: ${Formatters.currency(totalRec - totalGiv)}',
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headerStyle:
                pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headers: [
              l10n.eventTitle,
              l10n.giftTypeLabel,
              l10n.personName,
              l10n.villageCity,
              l10n.amountLabel,
              l10n.eventDate,
            ],
            data: items.map((it) {
              final e = it.entry;
              final dir = e.direction == AppConstants.dirReceived
                  ? l10n.receivedLabel
                  : l10n.givenLabel;
              final amt = e.giftType == AppConstants.giftItem
                  ? '${e.itemDescription ?? l10n.itemLabel}${e.amount > 0 ? ' (${Formatters.currency(e.amount)})' : ''}'
                  : Formatters.currency(e.amount);
              return [
                it.eventTitle,
                dir,
                e.personName,
                e.village ?? '-',
                amt,
                Formatters.date(e.entryDate, localeCode),
              ];
            }).toList(),
          ),
        ],
      ),
    );

    final bytes = await pdf.save();
    await _shareBytes(
      bytes,
      'vyavhar_full_register.pdf',
      'application/pdf',
    );
  }

  static Future<void> exportEventCsv({
    required EventRow event,
    required List<EntryRow> entries,
    required AppLocalizations l10n,
    required String localeCode,
  }) async {
    final buf = StringBuffer();
    buf.writeln(
      'Direction,Person Name,Village/City,Relation,Type,Amount,Item Description,Date,Notes',
    );
    for (final e in entries) {
      buf.writeln([
        _csvCell(e.direction == AppConstants.dirReceived
            ? l10n.receivedLabel
            : l10n.givenLabel),
        _csvCell(e.personName),
        _csvCell(e.village ?? ''),
        _csvCell(Formatters.relationLabel(l10n, e.relation)),
        _csvCell(e.giftType == AppConstants.giftCash
            ? l10n.cashLabel
            : l10n.itemLabel),
        _csvCell(e.amount.toStringAsFixed(0)),
        _csvCell(e.itemDescription ?? ''),
        _csvCell(Formatters.date(e.entryDate, localeCode)),
        _csvCell(e.notes ?? ''),
      ].join(','));
    }

    // Prepend UTF-8 BOM so Microsoft Excel renders Hindi Devanagari properly.
    final bytes = [0xEF, 0xBB, 0xBF, ...utf8.encode(buf.toString())];
    await _shareBytes(
      bytes,
      'vyavhar_${_safeFileName(event.title)}.csv',
      'text/csv',
    );
  }

  static Future<void> exportFullRegisterCsv({
    required List<PersonHistoryItem> items,
    required AppLocalizations l10n,
    required String localeCode,
  }) async {
    final buf = StringBuffer();
    buf.writeln(
      'Event,Direction,Person Name,Village/City,Relation,Type,Amount,Item Description,Date,Notes',
    );
    for (final it in items) {
      final e = it.entry;
      buf.writeln([
        _csvCell(it.eventTitle),
        _csvCell(e.direction == AppConstants.dirReceived
            ? l10n.receivedLabel
            : l10n.givenLabel),
        _csvCell(e.personName),
        _csvCell(e.village ?? ''),
        _csvCell(Formatters.relationLabel(l10n, e.relation)),
        _csvCell(e.giftType == AppConstants.giftCash
            ? l10n.cashLabel
            : l10n.itemLabel),
        _csvCell(e.amount.toStringAsFixed(0)),
        _csvCell(e.itemDescription ?? ''),
        _csvCell(Formatters.date(e.entryDate, localeCode)),
        _csvCell(e.notes ?? ''),
      ].join(','));
    }

    final bytes = [0xEF, 0xBB, 0xBF, ...utf8.encode(buf.toString())];
    await _shareBytes(bytes, 'vyavhar_full_register.csv', 'text/csv');
  }

  static pw.Widget _summaryCell(String label, String value) {
    return pw.Column(
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
        pw.SizedBox(height: 2),
        pw.Text(
          value,
          style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
        ),
      ],
    );
  }

  static pw.Widget _entriesTable(
    List<EntryRow> entries,
    AppLocalizations l10n,
    String localeCode,
  ) {
    return pw.TableHelper.fromTextArray(
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
      cellStyle: const pw.TextStyle(fontSize: 9.5),
      headers: [
        '#',
        l10n.personName,
        l10n.villageCity,
        l10n.relationLabel,
        l10n.amountLabel,
        l10n.eventDate,
      ],
      data: List.generate(entries.length, (idx) {
        final e = entries[idx];
        final val = e.giftType == AppConstants.giftItem
            ? '${e.itemDescription ?? l10n.itemLabel}${e.amount > 0 ? ' (${Formatters.currency(e.amount)})' : ''}'
            : Formatters.currency(e.amount);
        return [
          '${idx + 1}',
          e.personName,
          e.village ?? '-',
          Formatters.relationLabel(l10n, e.relation),
          val,
          Formatters.date(e.entryDate, localeCode),
        ];
      }),
    );
  }

  static String _csvCell(String value) {
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }

  static String _safeFileName(String input) {
    final cleaned = input.replaceAll(RegExp(r'[^\w\u0900-\u097F]+'), '_');
    return cleaned.isEmpty ? 'register' : cleaned;
  }

  static Future<void> _shareBytes(
    List<int> bytes,
    String fileName,
    String mimeType,
  ) async {
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, fileName));
    await file.writeAsBytes(bytes, flush: true);
    await Share.shareXFiles([XFile(file.path, mimeType: mimeType)]);
  }
}
