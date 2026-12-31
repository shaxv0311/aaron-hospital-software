import 'package:image/image.dart' as img;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:medlab_pro/features/registry/data/document_generator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('print headers embed the default and saved logo', () async {
    final custom = base64Encode(img.encodePng(img.Image(width: 17, height: 9)));
    for (final title in ['Laboratory Report', 'Laboratory Bill']) {
      final isBill = title == 'Laboratory Bill';
      final isSummary = title == 'Discharge Summary';
      final bytes = await generateA4Document(
        title: title,
        identity: 'Synthetic',
        lines: [],
        bill: isBill,
        sections: isSummary ? {'Diagnosis': 'Example'} : null,
        hospital: isBill
            ? {'name': 'Clinic', 'logo': custom}
            : isSummary
            ? {'logo': 'invalid'}
            : null,
        font: pw.Font.helvetica(),
      );
      final pdf = latin1.decode(bytes);
      expect(pdf, matches(RegExp(r'/Subtype\s*/Image')));
      expect(
        pdf,
        matches(RegExp(isBill ? r'/Width\s+17\b' : r'/Width\s+1254\b')),
      );
    }
  });

  test('Stored invoice charges sharing a label are preserved', () async {
    final bytes = await generateA4Document(
      title: 'Laboratory Bill',
      identity: 'Synthetic',
      bill: true,
      lines: List.generate(80, (i) => {'name': 'Category', 'price': i + 1}),
      font: pw.Font.helvetica(),
    );
    expect(
      RegExp(r'/Type\s*/Page\b').allMatches(latin1.decode(bytes)).length,
      greaterThan(1),
    );
  });
}
