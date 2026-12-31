import 'dart:ui' as ui;
import 'dart:io';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:medcore_clinical/app.dart';
import 'package:medcore_clinical/features/registry/presentation/responsive_table.dart';

import 'workflow_test.dart' show Fixtures;

void main() {
  final sizes = <ui.Size>[
    const ui.Size(360, 800),
    const ui.Size(390, 844),
    const ui.Size(768, 1024),
    const ui.Size(1024, 768),
    const ui.Size(1280, 720),
    const ui.Size(1366, 768),
    const ui.Size(1440, 900),
    const ui.Size(1536, 864),
    const ui.Size(1600, 900),
    const ui.Size(1920, 1080),
    const ui.Size(2560, 1440),
  ];

  for (final size in sizes) {
    testWidgets('MedCore populated routes at ${size.width}x${size.height}', (
      tester,
    ) async {
      Get.testMode = true;
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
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

      await tester.pumpWidget(
        RepaintBoundary(
          key: const ValueKey('responsive_capture'),
          child: HospitalApp(Fixtures()),
        ),
      );
      await tester.pumpAndSettle();
      if (Platform.environment['CAPTURE_UI'] == '1') {
        await captureResponsive(tester, 'medcore_clinical', '12_login', size);
      }
      await tester.enterText(find.byType(EditableText).first, 'test');
      await tester.enterText(find.byType(EditableText).last, 'synthetic');
      await tester.tap(find.text('Login →'));
      await tester.pumpAndSettle();
      final shell = tester.state(find.byType(Scaffold).first);
      final header = tester.state(find.byType(AppBar).first);
      final sidebar = size.width >= 1024
          ? tester.element(find.byKey(const PageStorageKey('sidebar')))
          : null;
      if (sidebar == null) {
        await tester.tap(find.byTooltip('Open navigation menu'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.widgetWithText(ListTile, 'Laboratory Reports'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Laboratory Reports'), findsOneWidget);
      expect(tester.state(find.byType(AppBar).first), same(header));
      Get.back();
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Patients'), findsOneWidget);
      for (final route in [
        '/patients',
        '/reports',
        '/discharges',
        '/templates',
        '/settings',
      ]) {
        Get.offAllNamed(route);
        await tester.pumpAndSettle();
        expect(tester.state(find.byType(Scaffold).first), same(shell));
        expect(tester.state(find.byType(AppBar).first), same(header));
        if (sidebar != null) {
          expect(
            tester.element(find.byKey(const PageStorageKey('sidebar'))),
            same(sidebar),
          );
        }
        final exception = tester.takeException();
        expect(exception, isNull, reason: 'Exception at $route');
        if (size.width >= 1024 &&
            const [
              '/patients',
              '/reports',
              '/discharges',
              '/bills',
              '/catalog',
              '/templates',
            ].contains(route)) {
          final listing = route == '/templates' || route == '/catalog'
              ? find.byType(ExpansionTile).first
              : find.byType(ResponsiveDataTable).first;
          final bounds = tester.getRect(listing);
          expect(bounds.left, closeTo(256 + 16, 1), reason: route);
          expect(bounds.right, closeTo(size.width - 16, 1), reason: route);
          if (route == '/patients') {
            expect(bounds.height, lessThan(150));
          }
        }
        if (Platform.environment['CAPTURE_UI'] == '1') {
          final ref = switch (route) {
            '/patients' => '13_patients',
            '/reports' => '16_laboratory_reports',
            '/discharges' => '10_discharge_listing',
            '/templates' => '22_discharge_templates',
            _ => '18_hospital_settings',
          };
          await captureResponsive(tester, 'medcore_clinical', ref, size);
        }
      }
      Get.reset();
    });
  }
}

Future<void> captureResponsive(
  WidgetTester tester,
  String app,
  String ref,
  ui.Size size,
) async {
  await tester.pumpAndSettle();
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('responsive_capture')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final directory = Directory('../../docs/verification/responsive/$app');
    directory.createSync(recursive: true);
    File(
      '${directory.path}/${app}_${ref}_${size.width.toInt()}x${size.height.toInt()}.png',
    ).writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}
