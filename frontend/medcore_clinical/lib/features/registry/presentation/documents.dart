import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:flutter/services.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../data/document_generator.dart';
import 'controller.dart';

export '../../../core/utils/date_formatter.dart'
    show AppDateFormatter, displayDate, parseDate;

String money(int cents) => (cents / 100).toStringAsFixed(2);
Map decodeMap(String? s) =>
    s != null && s.startsWith('{') ? jsonDecode(s) as Map : {};
List rows(String? s) =>
    s != null && s.startsWith('[') ? jsonDecode(s) as List : [];
Future<Uint8List> generateDocument(
  String title,
  String identity,
  List<Map> lines, {
  Map? hospital,
  Map? sections,
  String signature = '',
  List<String> consultants = const [],
  String note = '',
  bool bill = false,
}) async {
  final font = pw.Font.ttf(await rootBundle.load('assets/inter.ttf'));
  return generateA4Document(
    title: title,
    identity: identity,
    lines: lines,
    font: font,
    hospital: hospital,
    sections: sections,
    signature: signature,
    consultants: consultants,
    note: note,
    bill: bill,
  );
}

Future<String?> saveWindowsPdf(Uint8List bytes, String filename) async {
  final destination = await getSaveLocation(
    suggestedName: filename,
    acceptedTypeGroups: const [
      XTypeGroup(label: 'PDF document', extensions: ['pdf']),
    ],
    confirmButtonText: 'Save PDF',
  );
  if (destination == null) return null;
  if (!destination.path.toLowerCase().endsWith('.pdf')) {
    throw const FormatException('Choose a PDF file');
  }
  await XFile.fromData(
    bytes,
    mimeType: 'application/pdf',
    name: filename,
  ).saveTo(destination.path);
  return destination.path;
}

Future<bool> openWindowsPdf(String path) => launchUrl(
  Uri.file(path, windows: true),
  mode: LaunchMode.externalApplication,
);
Future<bool> printDocument(Uint8List bytes, String file) => Printing.layoutPdf(
  name: file,
  format: PdfPageFormat.a4,
  dynamicLayout: false,
  onLayout: (_) => bytes,
);
Future<void> document(
  BuildContext context,
  RegistryController c,
  String title,
  String identity,
  List<Map> lines, {
  Map? sections,
  String signature = '',
  List<String> consultants = const [],
  String note = '',
  bool bill = false,
  String action = 'preview',
}) async {
  if (c.exporting) return;
  c.exporting = true;
  try {
    final settings = await c.repo.list('settings');
    final h = settings.isEmpty
        ? <String, dynamic>{}
        : {...decodeMap(settings.first.content), 'name': settings.first.title};
    final bytes = await generateDocument(
      title,
      identity,
      lines,
      hospital: h,
      sections: sections,
      signature: signature,
      consultants: consultants,
      note: note,
      bill: bill,
    );
    final file = '${title.replaceAll(RegExp(r"[^a-zA-Z0-9-]"), "_")}.pdf';
    bool active = false;
    Future<void> dispatch(bool save) async {
      if (active) return;
      active = true;
      try {
        if (save &&
            !kIsWeb &&
            defaultTargetPlatform == TargetPlatform.windows) {
          final path = await saveWindowsPdf(bytes, file);
          if (path == null || !context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('PDF saved.'),
              action: SnackBarAction(
                label: 'Open',
                onPressed: () async {
                  try {
                    if (await openWindowsPdf(path)) return;
                  } catch (_) {}
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'No PDF viewer available. Open the saved file manually.',
                        ),
                      ),
                    );
                  }
                },
              ),
            ),
          );
        } else if (save) {
          await Printing.sharePdf(bytes: bytes, filename: file);
        } else {
          await printDocument(bytes, file);
        }
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                save
                    ? 'Could not save PDF. Check the destination and use a .pdf filename.'
                    : 'Could not open the print dialog. Check the selected printer.',
              ),
            ),
          );
        }
      } finally {
        active = false;
      }
    }

    Future<void> download() => dispatch(true);
    Future<void> printDoc() => dispatch(false);
    if (action == 'download') {
      await download();
      return;
    }
    if (action == 'print') {
      await printDoc();
      return;
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        child: SizedBox(
          width: 870,
          height: 940,
          child: Column(
            children: [
              Wrap(
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Back'),
                  ),
                  TextButton.icon(
                    onPressed: download,
                    icon: const Icon(Icons.download),
                    label: const Text('Download PDF'),
                  ),
                  FilledButton.icon(
                    onPressed: printDoc,
                    icon: const Icon(Icons.print),
                    label: const Text('Print'),
                  ),
                ],
              ),
              Expanded(
                child: PdfPreview(useActions: false, build: (_) => bytes),
              ),
            ],
          ),
        ),
      ),
    );
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to create or export document.')),
      );
    }
  } finally {
    c.exporting = false;
  }
}
