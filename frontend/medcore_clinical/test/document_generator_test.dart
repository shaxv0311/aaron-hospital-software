import 'package:image/image.dart' as img;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:medcore_clinical/features/registry/data/document_generator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('print headers embed the default and saved logo', () async {
    final custom = base64Encode(img.encodePng(img.Image(width: 17, height: 9)));
    for (final title in [
      'Laboratory Report',
      'Laboratory Bill',
      'Discharge Summary',
    ]) {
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

  test('Long signed discharge spans pages', () async {
    final bytes = await generateA4Document(
      title: 'Discharge Summary',
      identity: 'OP.No 01/2026 IP.No TEST 06 may 2026 10:30 AM',
      lines: [],
      consultants: const ['Dr. Example, MBBS', 'Dr. Second, MD'],
      signature: 'Dr. Example\nMBBS\nREG-7',
      sections: {
        'Diagnosis': 'Synthetic',
        'Diet Advice': 'Example content\n' * 120,
        'Instruction': 'Example',
        'Others': 'Test',
      },
      font: pw.Font.helvetica(),
    );
    expect(
      RegExp(r'/Type\s*/Page\b').allMatches(latin1.decode(bytes)).length,
      greaterThan(1),
    );
  });
  test('Incomplete inline values block discharge export', () async {
    await expectLater(
      generateA4Document(
        title: 'Discharge Summary',
        identity: 'Synthetic',
        lines: [],
        font: pw.Font.helvetica(),
        sections: {'Diagnosis': '{{missing}}'},
      ),
      throwsFormatException,
    );
  });
}
