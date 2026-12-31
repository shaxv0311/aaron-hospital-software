import 'dart:convert';

import 'package:medcore_clinical/core/widgets/labeled_field.dart';

import 'package:aaron_hospital_client/aaron_hospital_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medcore_clinical/core/widgets/date_picker_field.dart';
import 'package:medcore_clinical/features/operations/presentation/operations.dart';
import 'package:medcore_clinical/features/registry/presentation/controller.dart';

import 'workflow_test.dart' show Fixtures;

class _Records extends Fixtures {
  HospitalEntry? saved;
  @override
  Future<List<HospitalEntry>> list(String kind) async => kind == 'doctors'
      ? [
          HospitalEntry(
            id: 7,
            kind: kind,
            title: 'Example Doctor',
            content: '',
            qualification: 'MBBS',
            registrationNumber: 'REG-7',
          ),
          HospitalEntry(
            id: 8,
            kind: kind,
            title: 'Dr. Dr. Second',
            qualification: 'MD',
            registrationNumber: 'REG-8',
            content: '',
          ),
        ]
      : super.list(kind);
  @override
  Future<HospitalEntry> store(HospitalEntry entry) async => saved = entry;
}

class _Directory extends Fixtures {
  HospitalEntry? row;
  @override
  Future<List<HospitalEntry>> list(String kind) async => [?row];
  @override
  Future<HospitalEntry> store(HospitalEntry entry) async =>
      row = entry.copyWith(id: 42);
  @override
  Future<void> remove(HospitalEntry entry) async {
    row = null;
  }
}

void main() {
  test('Consultants use snapshots or the original single signature', () {
    expect(consultantLines({'signature': r'Dr. Dr. Example\nMBBS\nREG-7'}), [
      'Dr. Example, MBBS',
    ]);
    expect(
      consultantLines({
        'consultants': [
          {'name': 'Example', 'qualification': 'MBBS'},
          {'name': 'Dr. Second', 'qualification': 'MD'},
        ],
      }),
      ['Dr. Example, MBBS', 'Dr. Second, MD'],
    );
  });
  testWidgets('Template listing and View show blanks without raw tokens', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Operations('/templates', RegistryController(_Records())),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Diagnosis'));
    await tester.pumpAndSettle();
    expect(find.text('Presenting with ________'), findsOneWidget);
    await tester.tap(find.byTooltip('View Template'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      ),
      findsOneWidget,
    );
    expect(find.byType(SelectableText), findsNothing);
    expect(
      find.textContaining('{{Complaint}}', findRichText: true),
      findsNothing,
    );
  });
  testWidgets('Doctors add, search, view, edit and confirmed removal', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = _Directory();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: Operations('/doctors', RegistryController(repo))),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(Finder f) async {
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Add Doctor'));
    for (final (i, v) in ['Sample', 'MBBS'].indexed) {
      await tester.enterText(find.byType(TextFormField).at(i), v);
    }
    await tap(find.text('Save'));
    expect(find.text('Sample'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'absent');
    await tester.pumpAndSettle();
    expect(find.text('No matching doctors.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'MBBS');
    await tester.pumpAndSettle();
    await tap(find.byTooltip('View Doctor'));
    expect(find.text('View Doctor #42'), findsOneWidget);
    await tap(find.text('Close'));
    await tap(find.byTooltip('Edit Doctor'));
    await tester.enterText(find.byType(TextFormField).first, 'Updated');
    await tap(find.text('Save'));
    expect(find.text('Updated'), findsOneWidget);
    await tap(find.byTooltip('Delete Doctor'));
    await tap(find.text('Cancel'));
    expect(repo.row, isNotNull);
    await tap(find.byTooltip('Delete Doctor'));
    await tap(find.text('Confirm'));
    expect(repo.row, isNull);
  });
  testWidgets(
    'Search patient and doctor, then clear only the selected template',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 5000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final c = RegistryController(_Records());
      await c.refreshData();
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: Composer(c, null, null))),
      );
      await tester.pumpAndSettle();
      Future<void> tap(Finder f) async {
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      for (final (i, q) in ['Synthetic Patient', 'Example Doctor'].indexed) {
        final input = find.descendant(
          of: find.byType(DropdownMenu<int>).at(i),
          matching: find.byType(TextField),
        );
        await tap(input);
        await tester.enterText(input, q);
        await tester.pumpAndSettle();
        await tap(find.byType(MenuItemButton).hitTestable().first);
      }
      expect(find.text('Mobile:'), findsOneWidget);
      expect(find.text('0000'), findsWidgets);
      expect(find.text('Consultant:'), findsOneWidget);
      expect(
        find.text("Doctor's Signature\nDr. Example Doctor\nMBBS\nREG-7"),
        findsOneWidget,
      );
      final doctorSearch = find.descendant(
        of: find.byType(DropdownMenu<int>).at(1),
        matching: find.byType(TextField),
      );
      await tap(doctorSearch);
      await tester.enterText(doctorSearch, 'REG-8');
      await tester.pumpAndSettle();
      await tap(find.byType(MenuItemButton).hitTestable().first);
      expect(find.text('Dr. Second, MD'), findsOneWidget);
      expect(
        find.text("Doctor's Signature\nDr. Second\nMD\nREG-8"),
        findsOneWidget,
      );
      expect(find.textContaining('Dr. Example Doctor\nMBBS'), findsNothing);
      final editors = find.descendant(
        of: find.widgetWithText(LabeledField, 'Edit content for this patient'),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(editors.at(1), 'Preserved');
      final menu = find.byType(DropdownButtonFormField<int>).first;
      await tap(menu);
      await tap(find.text('Sample text').last);
      final inline = find.byWidgetPredicate(
        (w) =>
            w is TextFormField &&
            w.key == const ValueKey('Diagnosis:Complaint:16'),
      );
      await tester.enterText(inline, 'Synthetic value');
      await tester.pump();
      expect(find.text('Presenting with Synthetic value'), findsOneWidget);
      await tap(menu);
      await tap(find.text('Enter Manually').hitTestable().last);
      expect(find.text('Synthetic value'), findsNothing);
      expect(find.text('Preserved'), findsWidgets);
      expect(tester.widget<TextFormField>(editors.first).initialValue, '');
      await tap(menu);
      await tap(find.text('Sample text').last);
      expect(tester.widget<TextFormField>(inline).initialValue, '');
    },
  );
  testWidgets(
    'Stay dates are mandatory, allow same-day stays and reopen saved calendar days',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = _Records();
      final controller = RegistryController(repo);
      await controller.refreshData();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => TextButton(
                onPressed: () => Navigator.of(ctx).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        Scaffold(body: Composer(controller, 1, repo.saved)),
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      Future<void> tap(Finder finder) async {
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      Future<void> save() async {
        await tester.scrollUntilVisible(
          find.text('Save'),
          350,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('Save Draft'), findsNothing);
        expect(find.text('Preview'), findsNothing);
        final size = tester.getSize(find.widgetWithText(FilledButton, 'Save'));
        for (final label in ['Download', 'Print']) {
          expect(
            tester.getSize(find.widgetWithText(OutlinedButton, label)),
            size,
          );
        }
        await tap(find.text('Save'));
        if (find.text('Confirm').evaluate().isNotEmpty) {
          await tap(find.text('Confirm'));
        }
      }

      Future<void> openDate(int index) async {
        await tap(find.byIcon(Icons.calendar_month_outlined).at(index));
        expect(find.byType(CalendarDatePicker), findsOneWidget);
      }

      await tap(find.text('Open'));
      expect(find.text('Select Date'), findsNWidgets(2));
      await save();
      expect(repo.saved, isNull);
      await tester.scrollUntilVisible(
        find.text('Step 1: Select Patient and Doctor'),
        -350,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      final doctor = find.descendant(
        of: find.byType(DropdownMenu<int>).at(1),
        matching: find.byType(TextField),
      );
      await tap(doctor);
      await tester.enterText(doctor, 'Example');
      await tester.pumpAndSettle();
      await tap(find.byType(MenuItemButton).hitTestable().first);
      await openDate(0);
      await tap(find.text('6'));
      await tap(find.text('OK'));
      await openDate(1);
      final picker = tester.widget<CalendarDatePicker>(
        find.byType(CalendarDatePicker),
      );
      expect(picker.firstDate.day, 6);
      await tap(find.text('6'));
      await tap(find.text('OK'));
      final diagnosis = find.byKey(const ValueKey('Diagnosis-null'));
      await tester.scrollUntilVisible(
        diagnosis,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(diagnosis, 'Synthetic');
      await tester.pumpAndSettle();
      await save();
      expect(repo.saved!.locked, isTrue);
      final record = jsonDecode(repo.saved!.content);
      expect(record['from'], record['to']);
      expect(DateTime.parse(record['from']).day, 6);
      expect(DateTime.parse(record['from']).isUtc, isTrue);
      record['from'] = '2026-05-06T00:00:00.000Z';
      record['to'] = '2026-05-07T00:00:00.000Z';
      expect(record['summaryLocal'], isNotEmpty);
      repo.saved = repo.saved!.copyWith(
        locked: false,
        doctorIds: [8, 7],
        doctorId: 8,
        content: jsonEncode(record),
        summaryLocal: '2026-05-06T22:30:00.000',
      );
      await tap(find.text('Open'));
      expect(
        find.widgetWithText(AppDatePickerField, '06 May 2026'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(AppDatePickerField, '07 May 2026'),
        findsOneWidget,
      );
      expect(find.text('06 May 2026'), findsWidgets);
      expect(find.text('07 May 2026'), findsWidgets);
      expect(
        find.textContaining('Date & Time: 06 may 2026, 10:30 PM'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.schedule), findsNothing);
      await openDate(0);
      await tap(find.text('8'));
      await tap(find.text('OK'));
      expect(find.text('Select Date'), findsOneWidget);
      await openDate(1);
      expect(
        tester
            .widget<CalendarDatePicker>(find.byType(CalendarDatePicker))
            .firstDate,
        DateTime(2026, 5, 8),
      );
      await tap(find.text('8'));
      await tap(find.text('OK'));
      await save();
      final updated = jsonDecode(repo.saved!.content);
      expect(repo.saved!.doctorIds, [8, 7]);
      expect(updated['consultants'][0]['qualification'], 'MD');
      expect(updated['summaryLocal'], '2026-05-06T22:30:00.000');
      expect(updated['from'], '2026-05-08T00:00:00.000Z');
      expect(updated['to'], updated['from']);
    },
  );
}
