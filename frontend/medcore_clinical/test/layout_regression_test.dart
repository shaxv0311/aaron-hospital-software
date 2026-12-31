import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:aaron_hospital_client/aaron_hospital_client.dart';
import 'package:medcore_clinical/app.dart';
import 'package:medcore_clinical/core/utils/date_formatter.dart';
import 'package:medcore_clinical/core/widgets/date_picker_field.dart';
import 'package:medcore_clinical/features/operations/presentation/operations.dart';
import 'package:medcore_clinical/features/registry/domain/repository.dart';
import 'package:medcore_clinical/features/registry/presentation/controller.dart';
import 'package:medcore_clinical/features/registry/presentation/responsive_table.dart';
import 'package:medcore_clinical/features/registry/presentation/search_toolbar.dart';

class StressFixtures extends Fake implements Registry, LabAccountRegistry {
  StressFixtures({
    this.patientCount = 5,
    this.empty = false,
    this.templateCount = 1,
    this.reportCount = 1,
    this.failDischarges = false,
    this.initialLabUsername = 'lab.default',
    this.initialLabPassword,
  });
  final int patientCount;
  final removed = <int>{};
  @override
  Future<void> deletePatient(Patient patient) async {
    removed.add(patient.id!);
  }

  final bool empty;
  final int templateCount;
  final int reportCount;
  final bool failDischarges;
  final String initialLabUsername;
  final String? initialLabPassword;

  String storedLabUsername = '';
  String storedLabPassword = '';
  int configureLabCalls = 0;
  Completer<void>? pendingConfigureLab;

  @override
  Future<Map<String, String>> labLoginStatus() async {
    final user = storedLabUsername.isNotEmpty
        ? storedLabUsername
        : initialLabUsername;
    final includeInitial =
        storedLabPassword.isEmpty &&
        initialLabPassword != null &&
        initialLabPassword!.isNotEmpty;
    return {
      'username': user,
      if (includeInitial) 'initialPassword': initialLabPassword!,
    };
  }

  @override
  Future<void> configureLab(String username, String password) async {
    configureLabCalls++;
    if (pendingConfigureLab != null) {
      await pendingConfigureLab!.future;
    }
    storedLabUsername = username.trim().toLowerCase();
    if (password.isNotEmpty) {
      storedLabPassword = password;
    }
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
            address: '123 Clinical Parkway',
          ),
    ];
  }

  @override
  Future<List<LabReport>> reports() async {
    if (empty) return [];
    return [
      for (var i = 0; i < reportCount; i++)
        LabReport(
          id: i + 1,
          patientId: 1,
          test: 'Complete Blood Count, Liver Function Panel, Renal Profile & Electrolytes',
          requestKey: 'req-${i + 1}',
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
          released: true,
          date: DateTime.utc(2026, 12, 21),
          remarks: 'Reviewed',
        ),
    ];
  }

  @override
  Future<List<HospitalEntry>> list(String kind) async {
    if (empty) return [];
    if (kind == 'templates') {
      return [
        for (var i = 0; i < templateCount; i++)
          HospitalEntry(
            id: 10 + i,
            kind: kind,
            title: i == 0
                ? 'Very Long Discharge Template Title For Comprehensive Cardiology Follow-Up Care'
                : 'Diagnosis Template ${i + 1}',
            content: jsonEncode({
              'section': 'Diagnosis',
              'text': 'Patient diagnosed with {{Primary Diagnosis}} requiring {{Duration}} days monitoring.',
            }),
          ),
      ];
    }
    if (kind == 'discharges') {
      if (failDischarges) {
        throw StateError('Simulated discharges API error');
      }
      return [
        HospitalEntry(
          id: 1,
          kind: kind,
          patientId: 1,
          title: 'DS-1',
          locked: false,
          content: jsonEncode({
            'identity': 'Ananya Venkataramanan Subramanian Extended Very Long Patient Name Record    OP.No 999999/2026',
            'from': '2026-12-18T00:00:00.000Z',
            'to': '2026-12-21T00:00:00.000Z',
            'values': {},
            'selected': <String>[],
            'investigations': <Map<String, dynamic>>[],
            'rendered': {
              'Diagnosis': 'Clinical diagnosis',
              'Presenting Complaints': 'Fever',
              'On Examination': 'Stable',
              'Investigations': '',
              'Treatment Given': 'Supportive',
              'Course of the Hospital': 'Recovered',
              'Discharge Advice': 'Follow up',
            },
          }),
        ),
        HospitalEntry(
          id: 2,
          kind: kind,
          patientId: 1,
          title: 'DS-2',
          locked: true,
          content: jsonEncode({
            'identity': 'Finalized Summary Patient    OP.No 02/2026',
            'from': '2026-12-19T00:00:00.000Z',
            'to': '2026-12-22T00:00:00.000Z',
            'values': {},
            'selected': <String>[],
            'investigations': <Map<String, dynamic>>[],
            'rendered': {
              'Diagnosis': 'Finalized diagnosis',
              'Presenting Complaints': 'Cough',
              'On Examination': 'Afebrile',
              'Investigations': '',
              'Treatment Given': 'Rest',
              'Course of the Hospital': 'Improved',
              'Discharge Advice': 'Review',
            },
          }),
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
      ResponsiveTableColumn(label: 'OP.No', minWidth: 92),
      ResponsiveTableColumn(label: 'Patient Name', minWidth: 168, flex: 3),
      ResponsiveTableColumn(label: 'Age / Sex', minWidth: 110, flex: 1),
      ResponsiveTableColumn(label: 'Mobile Number', minWidth: 124, flex: 1),
      ResponsiveTableColumn(label: 'Actions', minWidth: 204),
    ];
    for (final width in [698.0, 991.333, 1280.17, 1536.666, 2512.0]) {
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
    'MedCore full-width layout, toolbar, alignment, templates, resize and dates',
    (tester) async {
      Get.testMode = true;
      await _loadFonts(tester);
      tester.view.physicalSize = const ui.Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(HospitalApp(StressFixtures(patientCount: 120)));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, 'doctor');
      await tester.enterText(find.byType(EditableText).last, 'synthetic');
      await tester.tap(find.text('Login →'));
      await tester.pumpAndSettle();

      // Verify Patients full width (16px desktop outlet padding), toolbar, actions & header alignment.
      final tableRect = tester.getRect(find.byType(ResponsiveDataTable));
      expect(tableRect.left, closeTo(256 + 16, 1));
      expect(tableRect.right, closeTo(1440 - 16, 1));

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
      await tester.tap(viewBtn);
      await tester.pumpAndSettle();
      expect(find.text('Patient Details'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // Verify Laboratory Reports date format (21 Dec 2026), calendar pickers and full width.
      Get.offAllNamed('/reports');
      await tester.pumpAndSettle();
      expect(find.byType(AppDatePickerField), findsNWidgets(2));
      expect(find.text('21 Dec 2026'), findsOneWidget);
      final reportTableRect = tester.getRect(find.byType(ResponsiveDataTable));
      expect(reportTableRect.left, closeTo(256 + 16, 1));
      expect(reportTableRect.right, closeTo(1440 - 16, 1));

      // Verify Discharge Summaries dates, calendar pickers & action buttons.
      Get.offAllNamed('/discharges');
      await tester.pumpAndSettle();
      expect(find.byType(AppDatePickerField), findsNWidgets(2));
      expect(find.text('18 Dec 2026'), findsOneWidget);
      expect(find.text('21 Dec 2026'), findsOneWidget);
      final dsRect = tester.getRect(find.byType(ResponsiveDataTable));
      expect(dsRect.left, closeTo(256 + 16, 1));
      expect(dsRect.right, closeTo(1440 - 16, 1));
      expect(
        tester.getRect(find.text('Print').first).right,
        lessThanOrEqualTo(dsRect.right),
      );

      // Verify all 9 Discharge Templates category containers share identical full width.
      Get.offAllNamed('/templates');
      await tester.pumpAndSettle();
      final tiles = find.byType(ExpansionTile);
      expect(tiles, findsNWidgets(sections.length));
      for (var i = 0; i < sections.length; i++) {
        final rect = tester.getRect(tiles.at(i));
        expect(rect.left, closeTo(256 + 16, 1));
        expect(rect.right, closeTo(1440 - 16, 1));
      }
      await tester.tap(find.text('Diagnosis'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Very Long Discharge Template Title For Comprehensive Cardiology Follow-Up Care',
        ),
        findsOneWidget,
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
    await tester.enterText(find.byType(EditableText).first, 'doctor');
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
      await tester.enterText(find.byType(EditableText).first, 'doctor');
      await tester.enterText(find.byType(EditableText).last, 'synthetic');
      await tester.tap(find.text('Login →'));
      await tester.pumpAndSettle();

      Get.offAllNamed('/reports');
      await tester.pumpAndSettle();
      await tester.tap(find.text('View Report').first);
      await tester.pumpAndSettle();
      expect(find.text('Laboratory Report Details'), findsOneWidget);

      // Simulate Browser Back from /reports/1 -> /reports.
      await tester.binding.handlePushRoute('/reports');
      await tester.pumpAndSettle();
      expect(find.text('Laboratory Report Details'), findsNothing);
      expect(find.text('LAB-1'), findsOneWidget);

      // Simulate Browser Forward from /reports -> /reports/1.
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
      await tester.enterText(find.byType(EditableText).first, 'doctor');
      await tester.enterText(find.byType(EditableText).last, 'synthetic');
      await tester.tap(find.text('Login →'));
      await tester.pumpAndSettle();

      expect(find.text('Showing 1–12 of 25 records'), findsOneWidget);
      await tester.tap(find.text('3'));
      await tester.pumpAndSettle();
      expect(find.text('Showing 25–25 of 25 records'), findsOneWidget);

      // Deleting the last item on page 3 returns to page 2 cleanly.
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

      // Searching resets to page 1.
      await tester.enterText(
        find.descendant(
          of: find.byType(SearchToolbar),
          matching: find.byType(TextField),
        ),
        'Ananya',
      );
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(find.text('Showing 1–1 of 1 records'), findsOneWidget);
    },
  );

  testWidgets(
    'Discharge Summary investigations toolbar, live preview and unpaginated tests',
    (tester) async {
      Get.testMode = true;
      await _loadFonts(tester);
      tester.view.physicalSize = const ui.Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = StressFixtures(patientCount: 2, reportCount: 2);
      final c = RegistryController(repo);
      await c.refreshData();
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: Composer(c, 1, null))),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Select Date').first,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byIcon(Icons.calendar_month_outlined).at(0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('21'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.calendar_month_outlined).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('21'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      final investigation = find.byWidgetPredicate(
        (w) => w is DropdownMenu<int> && w.menuHeight == 320,
      );
      await tester.scrollUntilVisible(
        investigation,
        240,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      final search = find.descendant(
        of: investigation,
        matching: find.byType(TextField),
      );
      expect(tester.widget<DropdownMenu<int>>(investigation).enabled, isTrue);
      await Scrollable.ensureVisible(tester.element(search), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(search);
      await tester.pumpAndSettle();
      await tester.enterText(search, 'LAB-1');
      await tester.pumpAndSettle();
      await tester.tap(find.byType(MenuItemButton).hitTestable().first);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Remove LAB-1'), findsOneWidget);
      await tester.tap(search);
      await tester.pumpAndSettle();
      await tester.enterText(search, 'LAB-2');
      await tester.pumpAndSettle();
      await tester.tap(find.byType(MenuItemButton).hitTestable().first);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Remove LAB-2'), findsOneWidget);
      await tester.tap(find.byTooltip('Remove LAB-1'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Remove LAB-1'), findsNothing);
      expect(find.byTooltip('Remove LAB-2'), findsOneWidget);
      expect(find.text('Reference Range'), findsWidgets);
      expect(find.textContaining('No casts, crystals'), findsWidgets);
      expect(
        find.textContaining(
          'Microscopic and descriptive finding with an intentionally long test name',
        ),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Discharge Templates categories maintain independent 12-record pagination',
    (tester) async {
      Get.testMode = true;
      await _loadFonts(tester);
      tester.view.physicalSize = const ui.Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        HospitalApp(StressFixtures(patientCount: 2, templateCount: 15)),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, 'doctor');
      await tester.enterText(find.byType(EditableText).last, 'synthetic');
      await tester.tap(find.text('Login →'));
      await tester.pumpAndSettle();

      Get.offAllNamed('/templates');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Diagnosis'));
      await tester.pumpAndSettle();
      expect(find.text('Showing 1–12 of 15 records'), findsOneWidget);
      await tester.ensureVisible(find.text('2').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('2').last);
      await tester.pumpAndSettle();
      expect(find.text('Showing 13–15 of 15 records'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Discharge Summaries default All/Draft+Finalized, newest-first and error state',
    (tester) async {
      Get.testMode = true;
      await _loadFonts(tester);
      tester.view.physicalSize = const ui.Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(HospitalApp(StressFixtures()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, 'doctor');
      await tester.enterText(find.byType(EditableText).last, 'synthetic');
      await tester.tap(find.text('Login →'));
      await tester.pumpAndSettle();

      Get.offAllNamed('/discharges');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'All'))
            .selected,
        isTrue,
      );
      expect(find.text('DS-2'), findsOneWidget);
      expect(find.text('DS-1'), findsOneWidget);
      expect(
        tester.getRect(find.text('DS-2')).top,
        lessThan(tester.getRect(find.text('DS-1')).top),
      );
      expect(find.text('Draft'), findsWidgets);
      expect(find.text('Finalized'), findsWidgets);
      expect(find.text('Showing 1–2 of 2 records'), findsOneWidget);
    },
  );

  testWidgets(
    'Discharge Summaries distinguishes API error from empty dataset',
    (tester) async {
      Get.testMode = true;
      await _loadFonts(tester);
      tester.view.physicalSize = const ui.Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        HospitalApp(StressFixtures(failDischarges: true)),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, 'doctor');
      await tester.enterText(find.byType(EditableText).last, 'synthetic');
      await tester.tap(find.text('Login →'));
      await tester.pumpAndSettle();
      Get.offAllNamed('/discharges');
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Unable to load records from the server. Check your connection and retry.',
        ),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsOneWidget);
    },
  );

  testWidgets(
    'Laboratory Software Login: default username, initial password, eye toggle, retain/update password & full-width button',
    (tester) async {
      Get.testMode = true;
      await _loadFonts(tester);
      tester.view.physicalSize = const ui.Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = StressFixtures(
        initialLabUsername: 'lab.medcore',
        initialLabPassword: 'InitialLabPass!1',
      );
      await tester.pumpWidget(HospitalApp(repo));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, 'doctor');
      await tester.enterText(find.byType(EditableText).last, 'synthetic');
      await tester.tap(find.text('Login →'));
      await tester.pumpAndSettle();

      Get.offAllNamed('/settings');
      await tester.pumpAndSettle();

      // 1. Default View: Username and initial setup password pre-filled in read-only mode;
      //    Save Login button hidden; Edit icon visible in top-right corner; eye icon toggles initial password.
      final userFieldFinder = find.byKey(const ValueKey('lab-username-field'));
      final passFieldFinder = find.byKey(const ValueKey('lab-password-field'));
      final toggleFinder = find.byKey(
        const ValueKey('lab-password-visibility-toggle'),
      );
      final editBtnFinder = find.byKey(const ValueKey('edit-lab-login-button'));
      final saveBtnFinder = find.byKey(const ValueKey('save-lab-login-button'));
      final cancelBtnFinder = find.byKey(
        const ValueKey('cancel-lab-login-button'),
      );

      await tester.scrollUntilVisible(
        passFieldFinder,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(editBtnFinder, findsOneWidget);
      expect(saveBtnFinder, findsNothing);
      expect(cancelBtnFinder, findsNothing);

      final userDefaultWidget = tester.widget<TextField>(userFieldFinder);
      expect(userDefaultWidget.readOnly, isTrue);
      expect(userDefaultWidget.controller!.text, 'lab.medcore');

      final passDefaultWidget = tester.widget<TextField>(passFieldFinder);
      expect(passDefaultWidget.readOnly, isTrue);
      expect(passDefaultWidget.controller!.text, 'InitialLabPass!1');
      expect(passDefaultWidget.obscureText, isTrue);

      // Eye toggle works in Default View when initial password is securely available.
      expect(find.byTooltip('Show Password'), findsOneWidget);
      await tester.tap(toggleFinder);
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(passFieldFinder).obscureText, isFalse);
      expect(find.byTooltip('Hide Password'), findsOneWidget);
      await tester.tap(toggleFinder);
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(passFieldFinder).obscureText, isTrue);

      // Edit icon sits to the right of the section heading; fields sit below it.
      final editBox = tester.getRect(editBtnFinder);
      final userBox = tester.getRect(userFieldFinder);
      expect(editBox.top, lessThan(userBox.top));
      expect(editBox.right, closeTo(userBox.right, 16));

      // 2. Enter Edit Mode -> verify editable Username & New Password, Cancel discards changes.
      await tester.ensureVisible(editBtnFinder);
      await tester.pumpAndSettle();
      await tester.tap(editBtnFinder);
      await tester.pumpAndSettle();
      expect(editBtnFinder, findsNothing);
      expect(saveBtnFinder, findsOneWidget);
      expect(cancelBtnFinder, findsOneWidget);
      expect(tester.widget<TextField>(userFieldFinder).readOnly, isFalse);
      expect(
        tester.widget<TextField>(userFieldFinder).controller!.text,
        'lab.medcore',
      );
      expect(tester.widget<TextField>(passFieldFinder).readOnly, isFalse);
      expect(tester.widget<TextField>(passFieldFinder).controller!.text, '');
      expect(tester.widget<TextField>(passFieldFinder).obscureText, isTrue);

      await tester.enterText(userFieldFinder, 'discarded.user');
      await tester.enterText(passFieldFinder, 'Discarded#99');
      await tester.ensureVisible(cancelBtnFinder);
      await tester.tap(cancelBtnFinder);
      await tester.pumpAndSettle();
      expect(saveBtnFinder, findsNothing);
      expect(editBtnFinder, findsOneWidget);
      expect(tester.widget<TextField>(userFieldFinder).readOnly, isTrue);
      expect(
        tester.widget<TextField>(userFieldFinder).controller!.text,
        'lab.medcore',
      );
      expect(
        tester.widget<TextField>(passFieldFinder).controller!.text,
        'InitialLabPass!1',
      );

      // 3. Re-enter Edit Mode: Eye toggle preserves text & cursor, invalid short password rejected.
      await tester.ensureVisible(editBtnFinder);
      await tester.pumpAndSettle();
      await tester.tap(editBtnFinder);
      await tester.pumpAndSettle();
      await tester.enterText(passFieldFinder, 'TypedSecret99');
      tester.widget<TextField>(passFieldFinder).controller!.selection =
          const TextSelection.collapsed(offset: 5);
      await tester.pump();
      await tester.tap(toggleFinder);
      await tester.pumpAndSettle();
      final passRevealed = tester.widget<TextField>(passFieldFinder);
      expect(passRevealed.obscureText, isFalse);
      expect(passRevealed.controller!.text, 'TypedSecret99');
      expect(
        passRevealed.controller!.selection,
        const TextSelection.collapsed(offset: 5),
      );
      await tester.tap(toggleFinder);
      await tester.pumpAndSettle();

      await tester.enterText(passFieldFinder, 'abc');
      await tester.ensureVisible(saveBtnFinder);
      await tester.tap(saveBtnFinder);
      await tester.pumpAndSettle();
      expect(
        find.text('Password must be at least 6 characters.'),
        findsOneWidget,
      );
      expect(repo.configureLabCalls, 0);

      // 4. Update username ONLY with empty password -> returns to read-only Default View with updated username.
      await tester.enterText(userFieldFinder, 'lab.updated');
      await tester.enterText(passFieldFinder, '');
      await tester.ensureVisible(saveBtnFinder);
      await tester.tap(saveBtnFinder);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(repo.configureLabCalls, 1);
      expect(repo.storedLabUsername, 'lab.updated');
      expect(repo.storedLabPassword, '');
      expect(saveBtnFinder, findsNothing);
      expect(editBtnFinder, findsOneWidget);
      expect(tester.widget<TextField>(userFieldFinder).readOnly, isTrue);
      expect(
        tester.widget<TextField>(userFieldFinder).controller!.text,
        'lab.updated',
      );
      expect(
        find.text('Laboratory login credentials updated successfully.'),
        findsWidgets,
      );

      // 5. Enter Edit Mode & update password -> loading indicator, duplicate submit guard, returns to Default View
      //    showing "Password configured" since password is now securely hashed & no longer initial.
      await tester.ensureVisible(editBtnFinder);
      await tester.pumpAndSettle();
      await tester.tap(editBtnFinder);
      await tester.pumpAndSettle();
      repo.pendingConfigureLab = Completer<void>();
      await tester.enterText(passFieldFinder, 'UpdatedLabPass1!');
      await tester.pumpAndSettle();
      await tester.ensureVisible(saveBtnFinder);
      await tester.tap(saveBtnFinder);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pump();
      expect(find.text('Saving...'), findsOneWidget);
      await tester.tap(saveBtnFinder);
      await tester.pump();
      expect(repo.configureLabCalls, 2);

      repo.pendingConfigureLab!.complete();
      await tester.pumpAndSettle();
      expect(repo.storedLabPassword, 'UpdatedLabPass1!');
      expect(saveBtnFinder, findsNothing);
      expect(tester.widget<TextField>(userFieldFinder).readOnly, isTrue);
      expect(
        tester.widget<TextField>(passFieldFinder).controller!.text,
        'Password configured',
      );
      expect(tester.widget<TextField>(passFieldFinder).obscureText, isFalse);

      // 6. Leaving Settings and reopening keeps updated username & "Password configured" in Default Read-Only View.
      Get.offAllNamed('/patients');
      await tester.pumpAndSettle();
      Get.offAllNamed('/settings');
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        passFieldFinder,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(saveBtnFinder, findsNothing);
      expect(tester.widget<TextField>(userFieldFinder).readOnly, isTrue);
      expect(
        tester.widget<TextField>(userFieldFinder).controller!.text,
        'lab.updated',
      );
      expect(
        tester.widget<TextField>(passFieldFinder).controller!.text,
        'Password configured',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Laboratory Software Login default view displays "Password configured" when password is hashed',
    (tester) async {
      Get.testMode = true;
      await _loadFonts(tester);
      tester.view.physicalSize = const ui.Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = StressFixtures(
        initialLabUsername: 'medlab.user',
        initialLabPassword: null,
      );
      await tester.pumpWidget(HospitalApp(repo));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, 'doctor');
      await tester.enterText(find.byType(EditableText).last, 'synthetic');
      await tester.tap(find.text('Login →'));
      await tester.pumpAndSettle();

      Get.offAllNamed('/settings');
      await tester.pumpAndSettle();

      final userField = find.byKey(const ValueKey('lab-username-field'));
      final passField = find.byKey(const ValueKey('lab-password-field'));
      await tester.scrollUntilVisible(
        passField,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<TextField>(userField).controller!.text,
        'medlab.user',
      );
      expect(tester.widget<TextField>(userField).readOnly, isTrue);
      expect(
        tester.widget<TextField>(passField).controller!.text,
        'Password configured',
      );
      expect(tester.widget<TextField>(passField).readOnly, isTrue);
      expect(tester.widget<TextField>(passField).obscureText, isFalse);
      expect(
        find.byKey(const ValueKey('lab-password-visibility-toggle')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('save-lab-login-button')), findsNothing);
      expect(
        find.byKey(const ValueKey('edit-lab-login-button')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
