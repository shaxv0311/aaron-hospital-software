import '../../../branding.dart';
import '../../../core/utils/date_formatter.dart' show displayDate;

import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

String reportValue(Object? value) {
  final text = value?.toString() ?? '';
  return text.trim().isEmpty || text == '\u2014' || text == '\u00e2\u20ac\u201d'
      ? '-'
      : text;
}

Future<Uint8List> generateA4Document({
  required String title,
  required String identity,
  required List<Map> lines,
  required pw.Font font,
  Map? hospital,
  Map? sections,
  String signature = '',
  List<String> consultants = const [],
  String note = '',
  bool bill = false,
}) async {
  if (sections != null &&
      sections.values.any(
        (value) =>
            value.toString().contains('{{') || value.toString().contains('}}'),
      )) {
    throw const FormatException('Incomplete template');
  }

  final pdf = pw.Document();
  final h = hospital ?? {};
  final teal = PdfColor.fromHex('#006763');
  final pale = PdfColor.fromHex('#F0F5F3');
  final border = PdfColor.fromHex('#BCC9C7');
  final bytes = logoBytes(h['logo']) ?? await bundledLogo();
  final logo = bytes == null ? null : pw.MemoryImage(bytes);

  pw.Widget heading(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 10, bottom: 5),
    child: pw.Text(
      text,
      style: pw.TextStyle(
        color: teal,
        fontSize: 12,
        fontWeight: pw.FontWeight.bold,
      ),
    ),
  );

  final investigationRows = <String, List<List<String>>>{};
  if (bill) {
    final seen = <String>{};
    for (final row in lines) {
      final category =
          row['category']?.toString() ??
          row['name']?.toString() ??
          'Laboratory';
      // Stored invoice lines already represent charges. Only group raw tests.
      if (row.containsKey('category') &&
          !seen.add((row['categoryId'] ?? category).toString())) {
        continue;
      }
      final amount = row['price'] ?? row['amount'] ?? 0;
      final cents = amount is int
          ? amount
          : int.tryParse(amount.toString()) ?? 0;
      investigationRows.putIfAbsent('Laboratory charges', () => []).add([
        category,
        (cents / 100).toStringAsFixed(2),
      ]);
    }
  } else {
    var orderedLines = List<Map>.from(lines);
    if (title.toLowerCase().contains('discharge')) {
      orderedLines.sort((a, b) {
        final ad = a['date']?.toString() ?? '';
        final bd = b['date']?.toString() ?? '';
        return ad.compareTo(bd);
      });
    }
    for (final row in orderedLines) {
      var category = row['category']?.toString() ?? 'Laboratory';
      if (title.toLowerCase().contains('discharge') && row['date'] != null) {
        final rawDate = row['date'].toString();
        final parsed = DateTime.tryParse(rawDate);
        final date = parsed == null ? rawDate : displayDate(parsed);
        final report = row['report']?.toString();
        category =
            '$date${report == null || report.isEmpty ? '' : ' | LAB-$report'} | $category';
      }
      investigationRows.putIfAbsent(category, () => []).add([
        row['name']?.toString() ?? '',
        reportValue(row['value']),
        reportValue(row['unit']),
        reportValue(row['range']),
      ]);
    }
  }

  List<pw.Widget> reportTables() => [
    for (final entry in investigationRows.entries) ...[
      heading(entry.key),
      pw.TableHelper.fromTextArray(
        headers: bill
            ? ['Laboratory Category', 'Amount (Rs.)']
            : ['Test Name', 'Result', 'Unit', 'Reference Range'],
        data: entry.value,
        headerStyle: pw.TextStyle(
          fontSize: 9,
          fontWeight: pw.FontWeight.bold,
          color: teal,
        ),
        cellStyle: const pw.TextStyle(fontSize: 9),
        headerDecoration: pw.BoxDecoration(color: pale),
        cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        border: pw.TableBorder.all(color: border, width: 0.5),
        columnWidths: bill
            ? {0: const pw.FlexColumnWidth(4), 1: const pw.FlexColumnWidth(1)}
            : {
                0: const pw.FlexColumnWidth(3),
                1: const pw.FlexColumnWidth(2),
                2: const pw.FlexColumnWidth(1.5),
                3: const pw.FlexColumnWidth(3),
              },
        cellAlignments: bill
            ? {0: pw.Alignment.centerLeft, 1: pw.Alignment.centerRight}
            : null,
      ),
    ],
  ];

  final hospitalDetails = [
    h['header']?.toString(),
    h['address']?.toString(),
    h['contact']?.toString(),
  ].where((value) => value != null && value.trim().isNotEmpty).join('  |  ');

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(36, 32, 36, 32),
      theme: pw.ThemeData.withFont(base: font, bold: font),
      maxPages: 200,
      header: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              if (logo != null)
                pw.Container(
                  width: 48,
                  height: 48,
                  margin: const pw.EdgeInsets.only(right: 12),
                  child: pw.Image(logo, fit: pw.BoxFit.contain),
                ),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      hospitalTitle(h['name']),
                      style: pw.TextStyle(
                        color: teal,
                        fontSize: 15,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    if (hospitalDetails.isNotEmpty)
                      pw.Text(
                        hospitalDetails,
                        style: const pw.TextStyle(fontSize: 8),
                      ),
                  ],
                ),
              ),
              pw.SizedBox(
                width: 145,
                child: pw.Text(
                  title,
                  textAlign: pw.TextAlign.right,
                  style: pw.TextStyle(
                    color: teal,
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          pw.Divider(color: teal, thickness: 1),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(8),
            margin: const pw.EdgeInsets.only(top: 5, bottom: 8),
            decoration: pw.BoxDecoration(
              color: pale,
              border: pw.Border.all(color: border, width: 0.5),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(identity, style: const pw.TextStyle(fontSize: 9)),
                if (context.pageNumber == 1 && consultants.isNotEmpty)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(top: 3),
                    child: pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Consultant: ',
                          style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Expanded(
                          child: pw.Text(
                            consultants.join('\n'),
                            style: const pw.TextStyle(fontSize: 9),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      footer: (context) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Expanded(
            child: pw.Text(
              h['footer']?.toString() ?? '',
              style: const pw.TextStyle(fontSize: 8),
            ),
          ),
          pw.Text(
            '${context.pageNumber} / ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 8),
          ),
        ],
      ),
      build: (context) => [
        if (sections == null)
          ...reportTables()
        else
          for (final entry in sections.entries) ...[
            heading(entry.key),
            if (entry.key == 'Investigations')
              ...reportTables()
            else
              pw.Text(
                entry.value.toString(),
                overflow: pw.TextOverflow.span,
                style: const pw.TextStyle(fontSize: 10),
              ),
          ],
        if (note.isNotEmpty) ...[
          heading(bill ? 'Bill Summary' : 'Laboratory Remarks'),
          pw.Text(note, style: const pw.TextStyle(fontSize: 10)),
        ],
        pw.Container(
          alignment: pw.Alignment.centerRight,
          padding: const pw.EdgeInsets.only(top: 32),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Container(width: 150, height: 0.6, color: border),
              pw.SizedBox(height: 5),
              pw.Text(
                sections == null
                    ? 'Authorized Signature'
                    : "Doctor's Signature\n$signature",
                textAlign: pw.TextAlign.right,
                style: const pw.TextStyle(fontSize: 9),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  return pdf.save();
}
