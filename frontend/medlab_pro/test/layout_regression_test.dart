import 'dart:convert';
import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:aaron_hospital_client/aaron_hospital_client.dart';
import 'package:medlab_pro/app.dart';
import 'package:medlab_pro/core/utils/date_formatter.dart';
import 'package:medlab_pro/core/widgets/date_picker_field.dart';
import 'package:medlab_pro/features/registry/domain/repository.dart';
import 'package:medlab_pro/features/registry/presentation/controller.dart';
import 'package:medlab_pro/features/registry/presentation/responsive_table.dart';
import 'package:medlab_pro/features/registry/presentation/search_toolbar.dart';

class StressFixtures extends Fake implements Registry {
  StressFixtures({this.patientCount = 5, this.empty = false});
  final int patientCount;
  final removed = <int>{};
  @override
  Future<void> deletePatient(Patient patient) async {
    removed.add(patient.id!);
  }

  final bool empty;
  bool reportReleased = false;

  @override
  Future<LabReport> submit(LabReport report) async {
    reportReleased = report.released;
    return report.copyWith(
      id: report.id ?? 1,
      test: 'Microscopic and descriptive finding with an intentionally long test name',
      result: jsonEncode([
        {
          'key': 'a',
          'name': 'Microscopic and descriptive finding with an intentionally long test name',
          'active': true,
          'category': 'Biochemistry & Clinical Pathology',
          'unit': 'mg/dL',
          'range': 'No casts, crystals, abnormal cells, or clinically significant organisms observed',
          'value': '12.4',
          'price': 50000,
          'categoryId': 1,
        },
      ]),
    );
  }

  @override
  Future<void> login(String email, String password) async {}

  @override
  Future<int> nextNumber(int year) async => 999999;

  @override
  Future<List<Patient>> patients() async {
    if (empty) return [];
    return [
      for (var i = 0; i < patientCount; i++)
        if (!removed.contains(i + 1))
          Patient(
            id: i + 1,
            name: i == 0
                ? 'Ananya Venkataramanan Subramanian Extended Very Long Patient Name Record'
                : 'Patient $i',
            year: 2026,
            serial: i == 0 ? 999999 : i + 1,
            age: 25 + (i % 50),
            unit: 'Years',
            sex: i.isEven ? 'Female' : 'Male',
            mobile: i == 0 ? '+91-9876543210-EXT1234' : '900000000$i',
            address: '123 Lab Parkway',
          ),
    ];
  }

  @override
  Future<List<LabReport>> reports() async {
    if (empty) return [];
    return [
      LabReport(
        id: 1,
        patientId: 1,
        test: 'Complete Blood Count, Liver Function Panel, Renal Profile & Electrolytes',
        requestKey: 'req-1',
        result: jsonEncode([
          {
            'key': 'a',
            'name': 'Microscopic and descriptive finding with an intentionally long test name',
            'active': true,
            'category': 'Biochemistry & Clinical Pathology',
            'unit': 'mg/dL',
            'range': 'No casts, crystals, abnormal cells, or clinically significant organisms observed',
            'value': '12.4',
            'price': 50000,
            'categoryId': 1,
          },
        ]),
        released: reportReleased,
        date: DateTime.utc(2026, 12, 21),
        remarks: 'Reviewed',
        invoice: jsonEncode({
          'total': 50000,
          'lines': [
            {'name': 'Biochemistry & Clinical Pathology', 'price': 50000},
          ],
        }),
      ),
    ];
  }

  @override
  Future<List<HospitalEntry>> list(String kind) async {
    if (empty) return [];
    if (kind == 'catalog') {
      return [
        HospitalEntry(
          id: 1,
          kind: kind,
          title: 'Comprehensive Biochemistry, Hematology & Clinical Pathology Panel',
          total: 50000,
          content: jsonEncode([
            {
              'key': 'a',
              'name': 'Microscopic and descriptive finding with an intentionally long test name',
              'unit': 'cells/hpf',
              'range': 'No casts, crystals, abnormal cells, or clinically significant organisms observed',
              'active': true,
            },
          ]),
        ),
      ];
    }
    return [];
  }
}

Future<void> _loadFonts(WidgetTester tester) async {
  await tester.runAsync(() async {
    await (FontLoader(
      'Inter',
    )..addFont(rootBundle.load('assets/inter.ttf'))).load();
    await (FontLoader(
      'SourceCodePro',
    )..addFont(rootBundle.load('assets/sourcecodepro.ttf'))).load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
}

void main() {
  tearDown(() => Get.reset());

  test('AppDateFormatter uses dd MMM yyyy consistently', () {
    expect(AppDateFormatter.format(DateTime(2026, 12, 21)), '21 Dec 2026');
    expect(AppDateFormatter.format(DateTime(2026, 5, 6)), '06 May 2026');
    expect(AppDateFormatter.format(DateTime(2026, 1, 9)), '09 Jan 2026');
    expect(AppDateFormatter.parse('21 Dec 2026'), DateTime.utc(2026, 12, 21));
    expect(AppDateFormatter.parse('21 dec 2026'), DateTime.utc(2026, 12, 21));
    expect(AppDateFormatter.parse('2026-12-21'), isNull);
    expect(AppDateFormatter.parse('21/12/2026'), isNull);
  });

  test('resolveTableWidths never exceeds fractional availableWidth', () {
    const columns = [
      ResponsiveTableColumn(label: 'OP.No', minWidth: 88),
      ResponsiveTableColumn(label: 'Patient Name', minWidth: 148, flex: 3),
      ResponsiveTableColumn(label: 'Age / Sex', minWidth: 100, flex: 1),
      ResponsiveTableColumn(label: 'Mobile Number', minWidth: 112, flex: 1),
      ResponsiveTableColumn(label: 'Last Test Date', minWidth: 108, flex: 1),
      ResponsiveTableColumn(label: 'Actions', minWidth: 200),
    ];
    for (final width in [756.0, 991.333, 1280.17, 1536.666, 2512.0]) {
      final resolved = resolveTableWidths(columns, width);
      final sum = resolved.columnWidths.fold<double>(0, (a, b) => a + b);
      expect(sum, lessThanOrEqualTo(width));
      expect(sum, greaterThan(width - 0.1));
      for (var i = 0; i < columns.length; i++) {
        expect(
          resolved.columnWidths[i],
          greaterThanOrEqualTo(columns[i].minWidth),
        );
      }
      expect(resolved.scrollsHorizontally, isFalse);
    }
    final narrow = resolveTableWidths(columns, 320);
    expect(narrow.scrollsHorizontally, isTrue);
    expect(narrow.tableWidth, narrow.minTableWidth);
  });

  testWidgets(
    'MedLab full-width layout, toolbar, actions, test master, new lab test, resize and dates',
    (tester) async {
      Get.testMode = true;
      await _loadFonts(tester);
      tester.view.physicalSize = const ui.Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(HospitalApp(StressFixtures(patientCount: 120)));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, 'lab');
      await tester.enterText(find.byType(EditableText).last, 'synthetic');
      await tester.tap(find.text('Login →'));
      await tester.pumpAndSettle();

      // Verify Patients full width (16px desktop outlet padding), toolbar, actions & date format.
      final tableRect = tester.getRect(find.byType(ResponsiveDataTable));
      expect(tableRect.left, closeTo(240 + 16, 1));
      expect(tableRect.right, closeTo(1440 - 16, 1));
      expect(find.text('21 Dec 2026'), findsWidgets);

      // Verify Header AppBar never tints or elevates on scroll.
      final appBar = tester.widget<AppBar>(find.byType(AppBar).first);
      expect(appBar.backgroundColor, Colors.white);
      expect(appBar.surfaceTintColor, Colors.transparent);
      expect(appBar.scrolledUnderElevation, 0);
      expect(appBar.elevation, 0);

      final toolbarRect = tester.getRect(find.byType(SearchToolbar));
      expect(toolbarRect.left, closeTo(tableRect.left, 1));
      expect(toolbarRect.right, closeTo(tableRect.right, 1));

      final searchFieldRect = tester.getRect(
        find.descendant(
          of: find.byType(SearchToolbar),
          matching: find.byType(TextField),
        ),
      );
      expect(searchFieldRect.left, closeTo(tableRect.left, 1));
      expect(searchFieldRect.width, lessThanOrEqualTo(448.5));

      final countRect = tester.getRect(find.text('120 patients'));
      expect(countRect.right, closeTo(tableRect.right, 1));

      final viewBtn = find.text('View Patient').first;
      final editBtn = find.byTooltip('Edit Patient').first;
      expect(tester.getRect(viewBtn).right, lessThanOrEqualTo(tableRect.right));
      expect(tester.getRect(editBtn).right, lessThanOrEqualTo(tableRect.right));

      // Verify Lab Reports Status column (Draft orange / Finalized green), full OP.No, calendar pickers & action buttons.
      Get.offAllNamed('/reports');
      await tester.pumpAndSettle();
      expect(find.byType(AppDatePickerField), findsNWidgets(2));
      expect(find.text('Status'), findsOneWidget);
      expect(find.text('Draft'), findsOneWidget);
      expect(find.text('999999/2026'), findsOneWidget);
      final testsHeader = tester.getRect(find.text('Tests'));
      final statusHeader = tester.getRect(find.text('Status'));
      final actionsHeader = tester.getRect(find.text('Actions'));
      expect(statusHeader.left, greaterThan(testsHeader.left));
      expect(actionsHeader.left, greaterThan(statusHeader.left));
      final draftText = tester.widget<Text>(find.text('Draft'));
      expect(draftText.style?.color, const Color(0xff9a3412));

      final reportsRect = tester.getRect(find.byType(ResponsiveDataTable));
      expect(reportsRect.left, closeTo(240 + 16, 1));
      expect(reportsRect.right, closeTo(1440 - 16, 1));
      expect(
        tester.getRect(find.byTooltip('Print').first).right,
        lessThanOrEqualTo(reportsRect.right),
      );

      // Editing & finalizing updates the Lab Reports Status badge immediately to green Finalized.
      await tester.tap(find.byTooltip('Edit Report').first);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Finalize Report'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Finalize Report'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(find.text('Finalized'), findsOneWidget);
      expect(find.text('Draft'), findsNothing);
      final finalizedText = tester.widget<Text>(find.text('Finalized'));
      expect(finalizedText.style?.color, const Color(0xff166534));

      Get.offAllNamed('/bills');
      await tester.pumpAndSettle();
      final billsRect = tester.getRect(find.byType(ResponsiveDataTable));
      expect(billsRect.left, closeTo(240 + 16, 1));
      expect(billsRect.right, closeTo(1440 - 16, 1));

      // Verify Test Master full-width category containers and expanded test table.
      Get.offAllNamed('/catalog');
      await tester.pumpAndSettle();
      final catTile = find.byType(ExpansionTile).first;
      final catRect = tester.getRect(catTile);
      expect(catRect.left, closeTo(240 + 16, 1));
      expect(catRect.right, closeTo(1440 - 16, 1));
      await tester.tap(find.textContaining('Comprehensive Biochemistry'));
      await tester.pumpAndSettle();
      final catTableRect = tester.getRect(find.byType(ResponsiveDataTable));
      expect(catTableRect.left, closeTo(catRect.left, 1));
      expect(catTableRect.right, closeTo(catRect.right, 1));
      expect(find.byTooltip('Edit Test'), findsOneWidget);
      expect(find.byTooltip('Delete Test'), findsOneWidget);

      // Verify New Lab Test full-width panels, Browse Patients pagination, date picker & editable fields.
      Get.offAllNamed('/requests');
      await tester.pumpAndSettle();
      expect(find.byType(AppDatePickerField), findsOneWidget);
      final cardRect = tester.getRect(find.byType(Card).first);
      expect(cardRect.left, closeTo(240 + 16, 1));
      expect(cardRect.right, closeTo(1440 - 16, 1));
      await tester.tap(find.text('Browse Patients'));
      await tester.pumpAndSettle();
      expect(find.text('Showing 1–12 of 120 records'), findsOneWidget);
      await tester.tap(find.text('Hide Patient Table'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Comprehensive Biochemistry'));
      await tester.pumpAndSettle();
      final resultTableRect = tester.getRect(
        find.byType(ResponsiveDataTable).first,
      );
      expect(resultTableRect.left, greaterThanOrEqualTo(cardRect.left));
      expect(resultTableRect.right, lessThanOrEqualTo(cardRect.right));
      expect(find.byKey(const ValueKey<String>('unit:a')), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('range:a')), findsOneWidget);
      expect(find.text('Min'), findsOneWidget);
      expect(find.text('Max'), findsOneWidget);
      expect(find.text('Minimum Range'), findsNothing);
      expect(find.byTooltip('Use numeric range'), findsOneWidget);
      await tester.ensureVisible(find.byTooltip('Use numeric range'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Use numeric range'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('Minimum Range')), findsOneWidget);
      expect(find.byKey(const ValueKey('Maximum Range')), findsOneWidget);
      expect(find.byKey(const ValueKey('Text range')), findsNothing);
      await tester.tap(find.byTooltip('Use text range'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('Text range')), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('a')), '14.2');
      await tester.pumpAndSettle();
      final body = Scrollable.of(
        tester.element(find.byType(ResponsiveDataTable).first),
        axis: Axis.vertical,
      ).position;
      body.jumpTo(body.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Total Bill Amount   Rs. 500.00'),
        findsOneWidget,
      );
      expect(find.text('1 category'), findsOneWidget);
      expect(find.text('1 test'), findsOneWidget);

      // Billing Summary uses red delete outline icon with Remove tooltip, centered, and updates counts/total when clicked.
      final removeIconFinder = find.byKey(
        const ValueKey<String>('remove-category-1'),
      );
      expect(removeIconFinder, findsOneWidget);
      expect(find.byTooltip('Remove'), findsOneWidget);
      final removeIconBtn = tester.widget<IconButton>(removeIconFinder);
      expect(removeIconBtn.color, const Color(0xffba1a1a));
      expect((removeIconBtn.icon as Icon).icon, Icons.delete_outline);
      await tester.scrollUntilVisible(
        removeIconFinder,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(removeIconFinder);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Total Bill Amount   Rs. 0.00'),
        findsOneWidget,
      );
      expect(find.text('0 categories'), findsOneWidget);
      expect(find.text('0 tests'), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(find.byKey(const ValueKey('a')))
            .controller!
            .text,
        '',
      );
      expect(tester.takeException(), isNull);

      // Continuous resizing + fractional sizes + text scaling / zoom factors.
      for (final size in const [
        ui.Size(1920, 1080),
        ui.Size(1536, 864),
        ui.Size(1366.75, 768.25),
        ui.Size(1279.5, 719.25),
        ui.Size(1024.33, 768.67),
        ui.Size(768, 1024),
        ui.Size(390, 844),
        ui.Size(360, 800),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Failed at $size');
      }
      for (final dpr in [0.8, 0.9, 1.0, 1.1, 1.25, 1.5]) {
        tester.view.devicePixelRatio = dpr;
        tester.view.physicalSize = ui.Size(1366 * dpr, 768 * dpr);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Failed at DPR $dpr');
      }
    },
  );

  testWidgets('Empty table renders cleanly without excessive whitespace', (
    tester,
  ) async {
    Get.testMode = true;
    await _loadFonts(tester);
    tester.view.physicalSize = const ui.Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(HospitalApp(StressFixtures(empty: true)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).first, 'lab');
    await tester.enterText(find.byType(EditableText).last, 'synthetic');
    await tester.tap(find.text('Login →'));
    await tester.pumpAndSettle();
    expect(find.text('No matching records'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Browser Back closes detail dialog and Forward reopens without infinite load',
    (tester) async {
      Get.testMode = true;
      await _loadFonts(tester);
      tester.view.physicalSize = const ui.Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(HospitalApp(StressFixtures()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, 'lab');
      await tester.enterText(find.byType(EditableText).last, 'synthetic');
      await tester.tap(find.text('Login →'));
      await tester.pumpAndSettle();

      Get.offAllNamed('/reports');
      await tester.pumpAndSettle();
      await tester.tap(find.text('View Report').first);
      await tester.pumpAndSettle();
      expect(find.text('Laboratory Report Details'), findsOneWidget);

      await tester.binding.handlePushRoute('/reports');
      await tester.pumpAndSettle();
      expect(find.text('Laboratory Report Details'), findsNothing);
      expect(find.text('LAB-1'), findsOneWidget);

      await tester.binding.handlePushRoute('/reports/1');
      await tester.pumpAndSettle();
      expect(find.text('Laboratory Report Details'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'PaginationFooter supports 0, 1, 12, 13, 24, 25, 50 and 100 records',
    (tester) async {
      await _loadFonts(tester);
      for (final total in [0, 1, 12, 13, 24, 25, 50, 100]) {
        var page = 1;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: StatefulBuilder(
                builder: (_, setState) => PaginationFooter(
                  totalRecords: total,
                  currentPage: page,
                  onPageChanged: (p) => setState(() => page = p),
                ),
              ),
            ),
          ),
        );
        final expectedEnd = total == 0 ? 0 : total.clamp(0, 12);
        final expectedStart = total == 0 ? 0 : 1;
        expect(
          find.text('Showing $expectedStart–$expectedEnd of $total records'),
          findsOneWidget,
        );
        if (total == 50) {
          await tester.tap(find.text('5'));
          await tester.pumpAndSettle();
          expect(find.text('Showing 49–50 of 50 records'), findsOneWidget);
        }
        if (total == 100) {
          expect(find.text('...'), findsOneWidget);
          expect(find.text('9'), findsOneWidget);
        }
      }
    },
  );

  testWidgets(
    'Patients search resets pagination and final-page deletion steps back cleanly',
    (tester) async {
      Get.testMode = true;
      await _loadFonts(tester);
      tester.view.physicalSize = const ui.Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(HospitalApp(StressFixtures(patientCount: 25)));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, 'lab');
      await tester.enterText(find.byType(EditableText).last, 'synthetic');
      await tester.tap(find.text('Login →'));
      await tester.pumpAndSettle();

      expect(find.text('Showing 1–12 of 25 records'), findsOneWidget);
      await tester.tap(find.text('3'));
      await tester.pumpAndSettle();
      expect(find.text('Showing 25–25 of 25 records'), findsOneWidget);

      final c = Get.find<RegistryController>();
      await tester.tap(find.byTooltip('Delete Patient'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(c.patients.length, 25);
      await tester.tap(find.byTooltip('Delete Patient'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(c.patients.length, 24);
      await tester.pumpAndSettle();
      expect(find.text('Showing 13–24 of 24 records'), findsOneWidget);
    },
  );
}
