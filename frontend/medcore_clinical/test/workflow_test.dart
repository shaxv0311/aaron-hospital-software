import 'package:printing/printing.dart';
// ignore: implementation_imports
import 'package:printing/src/interface.dart';

import 'dart:convert';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:aaron_hospital_client/aaron_hospital_client.dart';
import 'package:medcore_clinical/app.dart';
import 'package:medcore_clinical/features/registry/domain/repository.dart';
import 'package:medcore_clinical/features/registry/presentation/documents.dart';
import 'package:medcore_clinical/features/operations/presentation/operations.dart';

final line = {
  'key': 'a',
  'name': 'Test A',
  'active': true,
  'category': 'Group A',
  'unit': 'unit',
  'range': 'manual',
  'value': '0',
  'price': 50000,
  'categoryId': 1,
};
final syntheticReportLines = [
  line,
  {
    ...line,
    'key': 'b',
    'name': 'Zero Numeric Value',
    'category': 'Group A',
    'unit': 'mg/dL',
    'range': '0.0 – 12.5',
    'value': '0',
  },
  {
    ...line,
    'key': 'c',
    'name': 'Microscopic and descriptive finding with an intentionally long test name',
    'category': 'Group B',
    'unit': 'Descriptive',
    'range': 'No casts, crystals, abnormal cells, or clinically significant organisms observed',
    'value': 'Clear; occasional epithelial cells',
  },
  {
    ...line,
    'key': 'd',
    'name': 'Urine Protein',
    'category': 'Group B',
    'unit': 'Qualitative',
    'range': 'Negative',
    'value': 'Negative',
  },
];

class Fixtures extends Fake implements Registry {
  @override
  Future<void> login(String email, String password) async {}
  @override
  Future<int> nextNumber(int year) async => 2;
  @override
  Future<List<Patient>> patients() async => [
    Patient(
      id: 1,
      name: 'Synthetic Patient',
      year: 2026,
      serial: 1,
      age: 3,
      unit: 'Days',
      sex: 'Other',
      mobile: '0000',
      address: 'Test',
    ),
  ];
  @override
  Future<List<LabReport>> reports() async => [
    LabReport(
      id: 1,
      patientId: 1,
      test: 'Test A',
      requestKey: 'one',
      result: jsonEncode(syntheticReportLines),
      released: true,
      date: DateTime.utc(2026, 5, 6),
      remarks: '',
      invoice: jsonEncode({
        'total': 50000,
        'lines': [
          {'name': 'Group A', 'price': 50000},
        ],
      }),
    ),
  ];
  @override
  Future<List<HospitalEntry>> list(String kind) async => [
    if (kind == 'catalog')
      HospitalEntry(
        id: 1,
        kind: kind,
        title: 'Group A',
        total: 50000,
        content: jsonEncode([line]),
      ),
    if (kind == 'templates')
      HospitalEntry(
        id: 2,
        kind: kind,
        title: 'Sample text',
        content: jsonEncode({
          'section': 'Diagnosis',
          'text': 'Presenting with {{Complaint}}',
        }),
      ),
    if (kind == 'discharges')
      for (var i = 0; i < 12; i++)
        HospitalEntry(
          id: i + 1,
          kind: kind,
          patientId: i + 1,
          title: 'DS-${i + 1}',
          locked: i.isEven,
          content: jsonEncode({
            'identity':
                '${['Ananya Sharma', 'Ravi Kumar', 'Mary Long Family Name And Extended Patient Record', 'Priya Nair', 'Mohammed Abdul Rahman', 'Josephine Elizabeth Williams', 'Aarav Patel', 'Diya Krishnan', 'Samuel Thomas', 'Fatima Noor', 'Krishnaveni Subramanian', 'Daniel Matthew'][i]}    OP.No ${i + 1}/${2026 - i ~/ 3}',
            'from':
                '2026-${['01', '01', '02', '02', '03', '03', '04', '04', '05', '05', '06', '06'][i]}-${(i % 18 + 2).toString().padLeft(2, '0')}T00:00:00.000',
            'to':
                '2026-${['01', '01', '02', '02', '03', '03', '04', '04', '05', '06', '06', '07'][i]}-${(i % 18 + 6).toString().padLeft(2, '0')}T00:00:00.000',
            'values': {},
            'selected': <String>[],
            'investigations': <Map<String, dynamic>>[],
            'rendered': {
              for (final section in [
                'Diagnosis',
                'Presenting Complaints',
                'On Examination',
                'Treatment Given',
                'Course of the Hospital',
                'Discharge Advice',
                'Investigations',
              ])
                section: 'Synthetic $section',
            },
          }),
        ),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Display date and invalid dates', () {
    expect(displayDate(DateTime(2026, 5, 6)), '06 May 2026');
    expect(displayDate(DateTime(2026, 12, 21)), '21 Dec 2026');
    expect(parseDate('31 feb 2026'), isNull);
  });
  test('Inline fields insert at cursor and merge without altering source', () {
    final first = insertToken(
      'Baby presented with  for  days.',
      const TextSelection.collapsed(offset: 20),
      'Complaint',
    );
    final second = insertToken(
      first.text,
      TextSelection.collapsed(offset: first.text.indexOf(' days.')),
      'Duration',
    );
    expect(
      merge(second.text, 'Diagnosis', {
        'Diagnosis:Complaint': 'symptoms',
        'Diagnosis:Duration': '3',
      }),
      'Baby presented with symptoms for 3 days.',
    );
  });
  test('A4 export and multipage tables', () async {
    for (final name in ['Laboratory Report', 'Discharge Summary']) {
      final bytes = await generateDocument(
        name,
        'Synthetic Patient',
        List<Map>.generate(75, (_) => line),
        hospital: {
          'name': 'Test Hospital',
          'header': 'Synthetic verification',
          'footer': 'For testing only',
        },
        sections: name.startsWith('Discharge')
            ? {'Diagnosis': 'Test', 'Investigations': ''}
            : null,
      );
      expect(ascii.decode(bytes.take(4).toList()), '%PDF');
      expect(
        RegExp(r'/Type\s*/Page\b').allMatches(latin1.decode(bytes)).length,
        greaterThan(1),
      );
      if (Platform.environment['CAPTURE_UI'] == '1') {
        final single = await generateDocument(
          name,
          'Synthetic Patient',
          [line],
          hospital: {
            'name': 'Test Hospital',
            'header': 'Synthetic verification',
          },
          sections: name.startsWith('Discharge')
              ? {'Diagnosis': 'Test', 'Investigations': ''}
              : null,
        );
        final directory = Directory(
          name == 'Laboratory Report'
              ? '../../docs/verification/pdf/medcore_clinical'
              : '../../docs/verification/pdf',
        )..createSync(recursive: true);
        File('${directory.path}/${name.replaceAll(' ', '_')}_single.pdf')
            .writeAsBytesSync(single);
        directory.createSync(recursive: true);
        File('${directory.path}/${name.replaceAll(' ', '_')}.pdf')
            .writeAsBytesSync(bytes);
      }
    }
  });
  for (final size in const [
    ui.Size(360, 800),
    ui.Size(390, 844),
    ui.Size(768, 1024),
    ui.Size(1280, 1024),
    ui.Size(1024, 768),
    ui.Size(1280, 720),
    ui.Size(1366, 768),
    ui.Size(1440, 900),
    ui.Size(1920, 1080),
  ]) {
    testWidgets('Native navigation, forms and reports $size', (tester) async {
      Get.testMode = true;
      await tester.runAsync(() async {
        await (FontLoader(
          'Inter',
        )..addFont(rootBundle.load('assets/inter.ttf'))).load();
        await (FontLoader(
          'MaterialIcons',
        )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
        await (FontLoader(
          'SourceCodePro',
        )..addFont(rootBundle.load('assets/sourcecodepro.ttf'))).load();
      });
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const references = {
        10: '10_discharge_listing',
        11: '11_create_discharge',
        12: '12_login',
        13: '13_patients',
        14: '14_add_edit_patient',
        15: '15_patient_profile',
        16: '16_laboratory_reports',
        17: '17_report_details',
        18: '18_hospital_settings',
        22: '22_discharge_templates',
      };
      Future<void> capture(int ref) async {
        await tester.pumpAndSettle();
        if (Platform.environment['CAPTURE_UI'] != '1') return;
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('capture')),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final dir = Directory(
            '../../docs/verification/responsive/medcore_clinical',
          )..createSync(recursive: true);
          File(
            size == const ui.Size(1280, 1024)
                ? '../../docs/verification/$ref.png'
                : '${dir.path}/medcore_clinical_${references[ref]}_${size.width.toInt()}x${size.height.toInt()}.png',
          ).writeAsBytesSync(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }

      await tester.pumpWidget(
        RepaintBoundary(
          key: const ValueKey('capture'),
          child: HospitalApp(Fixtures()),
        ),
      );
      final previews =
          Platform.environment['CAPTURE_UI'] == '1' && Platform.isWindows;
      if (previews) {
        final original = PrintingPlatform.instance;
        PrintingPlatform.instance = CapturePrinter();
        addTearDown(() => PrintingPlatform.instance = original);
      }
      Future<void> verifyPreview(Finder button) async {
        await tester.tap(button);
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(PdfPreview),
            matching: find.byType(Image),
          ),
          findsWidgets,
        );
        await tester.tap(find.text('Back').last);
        await tester.pumpAndSettle();
      }

      await capture(12);
      await tester.enterText(find.byType(EditableText).first, 'test');
      await tester.enterText(find.byType(EditableText).last, 'synthetic');
      await tester.tap(find.text('Login →'));
      await capture(13);
      await tester.tap(
        size.width < 1200
            ? find.byTooltip('Add Patient')
            : find.text('Add Patient'),
      );
      await capture(14);
      expect(find.text('OP.No'), findsWidgets);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('View Patient'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View Patient'));
      await capture(15);
      await tester.tap(find.text('Edit Patient').last);
      await tester.pumpAndSettle();
      expect(find.text('Edit Patient'), findsWidgets);
      expect(find.text('OP.No'), findsWidgets);
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      Get.offAllNamed('/reports');
      await capture(16);
      await tester.ensureVisible(find.text('View Report'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View Report'));
      await capture(17);
      expect(find.text('Preview PDF'), findsOneWidget);
      if (previews) await verifyPreview(find.text('Preview PDF'));
      expect(find.text('Test A'), findsWidgets);
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      Get.offAllNamed('/templates');
      await capture(22);
      await tester.tap(find.text('Add Template').first);
      await tester.pumpAndSettle();
      expect(find.text('Template Content'), findsOneWidget);
      await tester.tap(find.text('Insert Input Field'));
      await tester.pumpAndSettle();
      expect(find.text('Input Field Name'), findsOneWidget);
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      expect(find.text('Diagnosis'), findsOneWidget);
      Get.offAllNamed('/discharges');
      await capture(10);
      expect(find.text('Discharge Summaries'), findsOneWidget);
      expect(find.text('DS-1'), findsOneWidget);
      expect(
        find.text('Mary Long Family Name And Extended Patient Record'),
        findsOneWidget,
      );
      expect(
        find.text('No discharge summaries match the filters.'),
        findsNothing,
      );

      final dischargeSearch = find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.hintText ==
                'Search by OP.No, Patient Name, or Summary Number',
      );
      await tester.enterText(dischargeSearch, 'Ananya');
      await tester.pumpAndSettle();
      expect(find.text('DS-1'), findsOneWidget);
      expect(find.text('DS-2'), findsNothing);
      await tester.enterText(dischargeSearch, 'no-such-discharge');
      await tester.pumpAndSettle();
      expect(
        find.text('No discharge summaries match the filters.'),
        findsOneWidget,
      );
      await tester.enterText(dischargeSearch, '');
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ChoiceChip, 'Draft'));
      await tester.pumpAndSettle();
      expect(find.text('Finalized'), findsWidgets);
      await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
      await tester.pumpAndSettle();

      final dateIcons = find.byIcon(Icons.calendar_month_outlined);
      expect(dateIcons, findsNWidgets(2));
      await tester.tap(dateIcons.at(0));
      await tester.pumpAndSettle();
      expect(find.byType(CalendarDatePicker), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(CalendarDatePicker),
          matching: find.text('1'),
        ),
      );
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear Dates'));
      await tester.pumpAndSettle();
      expect(find.text('DS-1'), findsOneWidget);

      expect(find.text('View'), findsWidgets);
      expect(find.text('Edit Draft'), findsWidgets);
      expect(find.text('PDF'), findsWidgets);
      expect(find.text('Print'), findsWidgets);
      expect(find.byType(SingleChildScrollView), findsWidgets);
      expect(find.byType(ListView), findsWidgets);
      final tableScroll = find
          .byWidgetPredicate(
            (w) =>
                w is SingleChildScrollView &&
                w.scrollDirection == Axis.horizontal,
          )
          .first;
      await tester.ensureVisible(find.text('View').first);
      await tester.pumpAndSettle();
      await tester.dragFrom(
        tester.getTopLeft(tableScroll) + const Offset(200, 25),
        const Offset(-500, 0),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('View').first);
      await tester.pumpAndSettle();
      if (previews) {
        await verifyPreview(find.text('View').first);
      }
      if (Platform.environment['CAPTURE_UI'] != '1') {
        await tester.tap(find.text('View').first);
        await tester.pump(const Duration(milliseconds: 500));
        if (find.text('Back').evaluate().isNotEmpty) {
          await tester.tap(find.text('Back').last);
          await tester.pump(const Duration(milliseconds: 500));
        }
        await tester.ensureVisible(find.text('Edit Draft').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Edit Draft').first);
        await tester.pumpAndSettle();
        expect(find.text('Step 1: Select Patient and Doctor'), findsOneWidget);
        Get.back();
        await tester.pumpAndSettle();
      }
      if (find.text('Create Discharge Summary').evaluate().isEmpty) {
        Scrollable.of(
          tester.element(find.text('View').first),
          axis: Axis.vertical,
        ).position.jumpTo(0);
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(find.text('Create Discharge Summary'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create Discharge Summary'));
      await capture(11);
      expect(find.text('Step 1: Select Patient and Doctor'), findsOneWidget);
      Get.back();
      await tester.pumpAndSettle();
      Get.offAllNamed('/settings');
      await capture(18);
      expect(find.text('Save Hospital Settings'), findsOneWidget);
      Get.reset();
    });
  }
}

// Widget tests lack the Windows printing channel. Render the actual first page
// with the PDFium DLL shipped by the desktop build.
class CaptureRaster extends PdfRaster {
  CaptureRaster(this.png, Uint8List pixels) : super(850, 1202, pixels);
  final Uint8List png;
  @override
  Future<Uint8List> toPng() async => png;
}

class CapturePrinter extends PrintingPlatform {
  @override
  Future<PrintingInfo> info() async => const PrintingInfo(canRaster: true);
  @override
  Stream<PdfRaster> raster(
    Uint8List document,
    List<int>? pages,
    double dpi,
  ) async* {
    final dir = Directory.systemTemp.createTempSync('pdf-preview-');
    try {
      final pdf = File('${dir.path}/preview.pdf')..writeAsBytesSync(document);
      final result = Process.runSync('python', [
        'test/render_preview.py',
        pdf.path,
      ]);
      expect(result.exitCode, 0, reason: result.stderr.toString());
      yield CaptureRaster(
        File('${dir.path}/preview_00.png').readAsBytesSync(),
        File('${dir.path}/preview.rgba').readAsBytesSync(),
      );
    } finally {
      dir.deleteSync(recursive: true);
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
