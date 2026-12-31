import 'dart:async';

import 'package:medcore_clinical/core/widgets/labeled_field.dart';

// ignore: deprecated_member_use
import 'package:flutter/material.dart'
    show AppLifecycleState, Size, ListTile, TextFormField;
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:aaron_hospital_client/aaron_hospital_client.dart';
import 'package:medcore_clinical/app.dart';
import 'package:medcore_clinical/features/auth/presentation/login.dart';
import 'package:medcore_clinical/features/registry/domain/repository.dart';
import 'package:medcore_clinical/features/registry/presentation/controller.dart';
import 'package:medcore_clinical/features/registry/presentation/workspace.dart';

class Saved extends Fake implements Registry, SessionRegistry {
  Completer<bool> pending = Completer();
  int restores = 0, clears = 0;
  final requests = <PageQuery>[];
  @override
  void Function()? onExpired;
  @override
  Future<bool> restore() {
    restores++;
    return pending.future;
  }

  @override
  Future<void> login(String email, String password) async {}
  @override
  Future<void> logout() async {
    clears++;
  }

  @override
  void invalidate() {}
  @override
  Future<DirectoryResult> directory(PageQuery q) async {
    requests.add(q);
    return DirectoryResult(patients: [], reports: [], latest: {}, total: 75);
  }
}

class BackgroundSettings extends Saved implements PublicBranding {
  int reads = 0;
  Completer<List<HospitalEntry>>? delayed;
  @override
  Future<int> nextNumber(int year) async => 1;
  @override
  Future<Map<String, String>> publicBrand() async => {};
  @override
  void invalidateSettings() {}
  @override
  Future<List<HospitalEntry>> list(String kind) async {
    reads++;
    return delayed?.future ??
        [
          HospitalEntry(
            kind: 'settings',
            title: 'Clinic $reads',
            content: '{}',
          ),
        ];
  }
}

void main() {
  testWidgets(
    'idle and resumed branding reads preserve Patients and a registration draft',
    (t) async {
      t.view.physicalSize = const Size(1440, 1000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      Get.testMode = true;
      final repo = BackgroundSettings()..pending.complete(true);
      await t.pumpWidget(HospitalApp(repo));
      await t.pumpAndSettle();
      final c = Get.find<RegistryController>();
      final shell = t.element(find.byType(Workspace));
      void checkPatients() {
        expect(t.element(find.byType(Workspace)), same(shell));
        expect(t.widget<Workspace>(find.byType(Workspace)).route, '/patients');
        expect(
          t
              .widget<ListTile>(find.widgetWithText(ListTile, 'Patients'))
              .selected,
          isTrue,
        );
        expect(
          t
              .widget<ListTile>(find.widgetWithText(ListTile, 'Settings'))
              .selected,
          isFalse,
        );
        expect(c.revision.value, 0);
        expect(repo.restores, 1);
        expect(repo.clears, 0);
      }

      Future<void> resume() async {
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await t.pumpAndSettle();
      }

      await t.pump(const Duration(minutes: 6));
      checkPatients();
      expect(repo.reads, 1);
      await resume();
      expect(find.text('Clinic 2'), findsOneWidget);
      checkPatients();
      final pending = Completer<List<HospitalEntry>>();
      repo.delayed = pending;
      await resume();
      await t.tap(find.text('Add Patient'));
      await t.pumpAndSettle();
      final field = find.descendant(
        of: find.widgetWithText(LabeledField, 'Patient Name *'),
        matching: find.byType(TextFormField),
      );
      await t.enterText(field, 'Unsubmitted patient');
      final draft = t.element(field);
      final route = Get.currentRoute;
      repo.delayed = null;
      await resume();
      pending.complete([
        HospitalEntry(kind: 'settings', title: 'Outdated', content: '{}'),
      ]);
      await t.pump(const Duration(minutes: 6));
      await t.pumpAndSettle();
      expect(find.text('Clinic 4'), findsOneWidget);
      expect(t.element(field), same(draft));
      expect(find.text('Unsubmitted patient'), findsOneWidget);
      expect(Get.currentRoute, route);
      checkPatients();
    },
  );

  tearDown(() => Get.reset());
  test(
    'A transient failure can be retried without discarding the session',
    () async {
      final r = Saved();
      final c = RegistryController(r);
      final first = c.initialize();
      expect(identical(first, c.initialize()), isTrue);
      r.pending.completeError(StateError('offline'));
      await expectLater(first, throwsStateError);
      expect(r.clears, 0);
      r.pending = Completer()..complete(true);
      expect(await c.initialize(), isTrue);
      expect(r.restores, 2);
    },
  );
  testWidgets(
    'Restoration gates protected requests, preserves the shell and logs out',
    (t) async {
      final r = Saved();
      Get.testMode = true;
      await t.pumpWidget(HospitalApp(r));
      await t.pump();
      expect(find.byType(Login), findsNothing);
      expect(r.requests, isEmpty);
      r.pending.complete(true);
      await t.pumpAndSettle();
      expect(r.restores, 1);
      expect(find.byType(Login), findsNothing);
      expect(r.requests.single.$1, 'patients');
      final c = Get.find<RegistryController>();
      final shell = t.element(find.byType(Workspace));
      c.query.value = 'a';
      await t.pump();
      c.query.value = 'abc';
      await t.pump();
      await t.pump(const Duration(milliseconds: 299));
      expect(r.requests.length, 1);
      await t.pumpAndSettle();
      expect(r.requests.last.$2, 'abc');
      await t.tap(find.byTooltip('Next page'));
      await t.pumpAndSettle();
      expect(r.requests.last.$3, 12);
      await c.refreshPage();
      await t.pumpAndSettle();
      expect(r.requests.last.$3, 0);
      Get.toNamed('/reports');
      await t.pumpAndSettle();
      expect(r.requests.last.$1, 'reports');
      expect(t.element(find.byType(Workspace)), same(shell));
      expect(Get.find<RegistryController>(), same(c));
      r.onExpired!();
      await t.pumpAndSettle();
      expect(r.clears, 1);
      expect(find.byType(Login), findsOneWidget);
      Get.toNamed('/patients');
      await t.pumpAndSettle();
      expect(find.byType(Workspace), findsNothing);
      expect(find.byType(Login), findsOneWidget);
    },
  );
  testWidgets('Missing session leaves protected data unloaded', (t) async {
    final r = Saved();
    r.pending.complete(false);
    await t.pumpWidget(HospitalApp(r));
    await t.pumpAndSettle();
    expect(find.byType(Login), findsOneWidget);
    expect(r.requests, isEmpty);
  });
}
