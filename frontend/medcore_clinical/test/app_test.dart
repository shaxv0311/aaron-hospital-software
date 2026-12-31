import 'dart:async';

import 'package:medcore_clinical/features/registry/presentation/controller.dart';
import 'package:medcore_clinical/server_url.dart';
import 'package:aaron_hospital_client/aaron_hospital_client.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medcore_clinical/app.dart';
import 'package:medcore_clinical/features/registry/domain/repository.dart';
import 'package:get/get.dart';

class Stub extends Fake implements Registry {
  @override
  Future<int> nextNumber(int year) async => 1;
  @override
  Future<void> login(String email, String password) async {}
  @override
  Future<List<Patient>> patients() async => [];
  @override
  Future<List<LabReport>> reports() async => [];
}

void main() {
  test('Failed sign-in and retry do not expose exception details', () async {
    final c = RegistryController(Stub());
    expect(
      await c.execute(() async {
        throw StateError('private diagnostic');
      }, login: true),
      isFalse,
    );
    expect(c.error.value, isNot(contains('private diagnostic')));
    expect(c.authorized, isFalse);
    expect(c.busy.value, isFalse);
    expect(await c.execute(c.refreshData), isTrue);
    expect(c.error.value, isEmpty);
    expect(c.authorized, isTrue);
  });
  test(
    'In-flight submissions block a duplicate and release after a failure',
    () async {
      final c = RegistryController(Stub());
      final pending = Completer<void>();
      final first = c.execute(() => pending.future);
      var duplicate = false;
      expect(
        await c.execute(() async {
          duplicate = true;
        }),
        isFalse,
      );
      expect(duplicate, isFalse);
      pending.completeError(StateError('offline'));
      expect(await first, isFalse);
      expect(c.error.value, isNotEmpty);
      expect(c.busy.value, isFalse);
      expect(await c.execute(() async {}), isTrue);
    },
  );

  test('Release endpoints require HTTPS and reject embedded credentials', () {
    for (final url in [
      '',
      'http://localhost:8080/',
      'https://example.invalid/?token=demo',
      'https://staff@example.invalid',
      'https://example.invalid/#fragment',
    ]) {
      expect(
        () => backendAddress(explicit: url, release: true),
        throwsFormatException,
      );
    }
    expect(
      backendAddress(explicit: 'https://example.invalid/api', release: true),
      'https://example.invalid/api/',
    );
  });
  testWidgets('Independent MedCore Clinical entry point', (tester) async {
    Get.testMode = true;
    await tester.pumpWidget(HospitalApp(Stub()));
    await tester.pumpAndSettle();
    expect(find.text('Sign in to Aaron Hospital'), findsOneWidget);
    expect(find.text('Login →'), findsOneWidget);
    expect(find.text('MedLab Pro'), findsNothing);
    await tester.tap(find.text('Login →'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your username and password.'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, 'test');
    await tester.enterText(find.byType(EditableText).last, 'synthetic');
    await tester.tap(find.text('Login →'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Add Patient'), findsOneWidget);
    await tester.tap(find.byTooltip('Add Patient'));
    await tester.pumpAndSettle();
    expect(find.text('Patient Registration'), findsOneWidget);
    final field = find.byType(EditableText).first;
    await tester.enterText(field, '12345');
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final ratio in [1.0, 1.25, 1.5]) {
      tester.view.devicePixelRatio = ratio;
      for (final size in [const Size(1024, 768), const Size(1920, 1080)]) {
        tester.view.physicalSize = size * ratio;
        await tester.pumpAndSettle();
        expect(tester.widget<EditableText>(field).controller.text, '12345');
        expect(tester.takeException(), isNull);
      }
    }
    Get.reset();
  });
}
