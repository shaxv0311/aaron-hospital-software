import 'package:printing/printing.dart';
// ignore: implementation_imports
import 'package:printing/src/interface.dart';

import 'dart:convert';

import 'package:flutter/widgets.dart';

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:aaron_hospital_client/aaron_hospital_client.dart';
import 'package:medlab_pro/app.dart';
import 'package:medlab_pro/features/registry/domain/repository.dart';
import 'package:medlab_pro/features/registry/presentation/documents.dart';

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
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Display date and invalid dates', () {
    expect(displayDate(DateTime(2026, 5, 6)), '06 May 2026');
    expect(displayDate(DateTime(2026, 12, 21)), '21 Dec 2026');
    expect(parseDate('31 feb 2026'), isNull);
  });

  test('A4 export and multipage tables', () async {
    for (final name in ['Laboratory Report', 'Laboratory Bill']) {
      final bill = name.endsWith('Bill');
      final bytes = await generateDocument(
        name,
        'Synthetic Patient',
        List<Map>.generate(
          75,
          (i) => bill
              ? {...line, 'category': 'Category $i', 'categoryId': i}
              : line,
        ),
        bill: bill,
        hospital: {
          'name': 'Test Hospital',
          'header': 'Synthetic verification',
          'footer': 'For testing only',
        },
        note: bill ? 'Total Rs. 37500.00' : '',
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
          bill: bill,
          hospital: {
            'name': 'Test Hospital',
            'header': 'Synthetic verification',
          },
          note: bill ? 'Total Rs. 500.00' : '',
          sections: name.startsWith('Discharge')
              ? {'Diagnosis': 'Test', 'Investigations': ''}
              : null,
        );
        final directory = Directory('../../docs/verification/pdf')
          ..createSync(recursive: true);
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
        0: '00_login',
        1: '01_patients',
        2: '02_add_edit_patient',
        3: '03_patient_profile',
        4: '04_test_master',
        5: '05_report_preview',
        6: '06_settings',
        7: '07_billing',
        8: '08_new_lab_test',
        9: '09_finalization',
        19: '19_bill_preview',
        20: '20_report_preview',
        21: '21_reports_listing',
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
          final dir = Directory('../../docs/verification/responsive/medlab_pro')
            ..createSync(recursive: true);
          File(
            size == const ui.Size(1280, 1024)
                ? '../../docs/verification/$ref.png'
                : '${dir.path}/medlab_pro_${references[ref]}_${size.width.toInt()}x${size.height.toInt()}.png',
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
      Future<void> preview(String button, int ref) async {
        await tester.ensureVisible(find.text(button));
        await tester.pumpAndSettle();
        await tester.tap(find.text(button));
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await tester.pumpAndSettle();
        expect(find.byType(PdfPreview), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(PdfPreview),
            matching: find.byType(Image),
          ),
          findsWidgets,
        );
        await capture(ref);
        await tester.tap(find.text('Back').last);
        await tester.pumpAndSettle();
      }

      await capture(0);
      await tester.enterText(find.byType(EditableText).first, 'test');
      await tester.enterText(find.byType(EditableText).last, 'synthetic');
      await tester.tap(find.text('Login →'));
      await capture(1);
      await tester.tap(
        size.width < 1200
            ? find.byTooltip('Add Patient')
            : find.text('Add Patient'),
      );
      await capture(2);
      expect(find.text('OP.No'), findsWidgets);
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('View Patient'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View Patient'));
      await capture(3);
      await tester.tap(find.text('Laboratory Reports').last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('View Report'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View Report'));
      await tester.pumpAndSettle();
      expect(find.text('Laboratory Report Details'), findsOneWidget);
      if (previews) await preview('Preview PDF', 5);
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit Patient').last);
      await tester.pumpAndSettle();
      expect(find.text('Edit Patient'), findsWidgets);
      expect(find.text('OP.No'), findsWidgets);
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      Get.offAllNamed('/reports');
      await capture(21);
      await tester.ensureVisible(find.text('View Report'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View Report'));
      await tester.pumpAndSettle();
      if (previews) await preview('Preview PDF', 20);
      expect(find.text('Test A'), findsWidgets);
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Edit Report'));
      await tester.pumpAndSettle();
      final finalize = find.text('Finalize Correction');
      await tester.dragUntilVisible(
        finalize,
        find.byType(ListView).last,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(finalize);
      await capture(9);
      expect(find.text('Confirm Report Finalization'), findsOneWidget);
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back').last);
      await tester.pumpAndSettle();
      Get.offAllNamed('/bills');
      await capture(7);
      if (previews) await preview('View Bill', 19);
      expect(find.text('Rs. 500.00'), findsOneWidget);
      Get.offAllNamed('/catalog');
      await capture(4);
      expect(find.text('Add Category'), findsOneWidget);
      Get.offAllNamed('/requests');
      await tester.pumpAndSettle();
      final groupA = find.textContaining('Group A');
      await tester.dragUntilVisible(
        groupA,
        find.byType(ListView).last,
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      await tester.tap(groupA);
      await capture(8);
      final firstResultField = find.byKey(const ValueKey('a'));
      await tester.dragUntilVisible(
        firstResultField,
        find.byType(ListView).last,
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      await tester.enterText(firstResultField, '0');
      await tester.pumpAndSettle();
      final totalBill = find.textContaining('Total Bill Amount   Rs. 500.00');
      await tester.dragUntilVisible(
        totalBill,
        find.byType(ListView).last,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      expect(totalBill, findsOneWidget);
      Get.offAllNamed('/settings');
      await capture(6);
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
