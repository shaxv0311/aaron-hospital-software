import 'dart:convert';

import 'package:medcore_clinical/features/registry/domain/repository.dart';

import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';

import 'package:aaron_hospital_client/aaron_hospital_client.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:medcore_clinical/app.dart';
import 'package:medcore_clinical/branding.dart';
import 'package:medcore_clinical/features/registry/presentation/controller.dart';

import 'app_test.dart' show Stub;

class Picker extends FileSelectorPlatform {
  final bytes = img.encodeJpg(img.Image(width: 3, height: 5));
  @override
  Future<XFile?> openFile({
    List<XTypeGroup>? acceptedTypeGroups,
    String? initialDirectory,
    String? confirmButtonText,
  }) async =>
      XFile.fromData(bytes, name: 'clinic.jpeg', mimeType: 'image/jpeg');
}

class BrandRepo extends Stub {
  HospitalEntry? saved;
  bool fail = false;
  @override
  Future<List<HospitalEntry>> list(String kind) async => [
    if (kind == 'settings' && saved != null) saved!,
  ];
  @override
  Future<HospitalEntry> store(HospitalEntry entry) async {
    if (fail) throw StateError('offline');
    return saved = entry.copyWith(revision: entry.revision + 1);
  }
}

class StartupRepo extends BrandRepo implements SessionRegistry, PublicBranding {
  int calls = 0;
  @override
  Future<Map<String, String>> publicBrand() async => {'name': 'Public Clinic'};
  @override
  Future<List<HospitalEntry>> list(String kind) async {
    calls++;
    return super.list(kind);
  }

  @override
  void invalidateSettings() {}
}

void main() {
  testWidgets('startup and sidebar use local branding', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Get.testMode = true;
    final repo = BrandRepo();
    await tester.pumpWidget(HospitalApp(repo));
    await tester.pumpAndSettle();
    expect(find.text('Aaron Hospital'), findsOneWidget);
    expect(find.text(moduleName), findsOneWidget);
    final logo = tester.widget<HospitalLogo>(find.byType(HospitalLogo));
    expect(logo.size, 40);
    expect(logo.bytes, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings branding on startup and resume', (tester) async {
    final repo = StartupRepo();
    repo.saved = HospitalEntry(
      kind: 'settings',
      title: 'Restored',
      content: '{}',
    );
    final restored = RegistryController(repo);
    await restored.initialize();
    await tester.pump();
    expect(restored.brand.value.name, 'Restored');
    repo.saved!.title = 'Renamed elsewhere';
    await restored.refreshBrand(fresh: true);
    expect(restored.brand.value.name, 'Renamed elsewhere');
    expect(repo.calls, 2);
    expect(restored.loadingSettings.value, isFalse);
  });

  tearDown(Get.reset);
  test('blank name and corrupt data fall back, PNG and JPEG decode', () {
    final brand = HospitalBrand.from({'name': '  ', 'logo': 'AAAA'});
    expect(brand.name, 'Aaron Hospital');
    expect(brand.logo, isNull);
    final image = img.Image(width: 4, height: 2);
    for (final bytes in [img.encodePng(image), img.encodeJpg(image)]) {
      expect(logoBytes(base64Encode(bytes)), bytes);
    }
    expect(
      logoBytes(base64Encode(img.encodePng(img.Image(width: 1025, height: 1)))),
      isNull,
    );
  });
  testWidgets('the bundled default logo is a decodable square PNG', (
    tester,
  ) async {
    final bytes = await tester.runAsync(bundledLogo);
    expect(bytes, isNotNull);
    final image = img.decodePng(bytes!);
    expect(image, isNotNull);
    expect(image!.width, image.height);
    expect(image.width, greaterThan(0));
  });
  testWidgets('default asset and aspect ratio', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: HospitalLogo(null),
      ),
    );
    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as AssetImage).assetName,
      'assets/images/aaron_hospital_logo.png',
    );
    expect(image.fit, BoxFit.contain);
    await tester.pumpAndSettle();
  });
  testWidgets(
    'shared settings, navigation, failed save, reactive name and reset',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1050);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Get.testMode = true;
      final bytes = img.encodePng(img.Image(width: 4, height: 2));
      final repo = BrandRepo()
        ..saved = HospitalEntry(
          kind: 'settings',
          title: 'Clinic',
          content: jsonEncode({'address': 'Road', 'logo': base64Encode(bytes)}),
        );
      await tester.pumpWidget(HospitalApp(repo));
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();
      expect(find.text('Clinic'), findsOneWidget);
      expect(
        tester.widget<HospitalLogo>(find.byType(HospitalLogo).first).bytes,
        bytes,
      );
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      final name = 'Central Hospital ' * 18;
      await tester.enterText(find.byType(EditableText).first, '  $name  ');
      await tester.tap(find.text('Reset to Default Logo'));
      await tester.pump();
      repo.fail = true;
      await tester.tap(find.text('Save Hospital Settings'));
      await tester.pumpAndSettle();
      final c = Get.find<RegistryController>();
      expect(c.brand.value.name, 'Clinic');
      expect(c.brand.value.logo, bytes);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      repo.fail = false;
      await tester.tap(find.text('Save Hospital Settings'));
      await tester.pumpAndSettle();
      expect(c.brand.value.name, name.trim());
      expect(
        tester.widgetList<Title>(find.byType(Title)).last.title,
        '${name.trim()} — $moduleName',
      );
      expect(
        tester.widget<HospitalLogo>(find.byType(HospitalLogo).first).bytes,
        isNull,
      );
      expect(c.brand.value.logo, isNull);
      expect(find.text(name.trim()), findsWidgets);
      expect(jsonDecode(repo.saved!.content), {'address': 'Road'});
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      final previous = FileSelectorPlatform.instance;
      final picker = Picker();
      FileSelectorPlatform.instance = picker;
      addTearDown(() => FileSelectorPlatform.instance = previous);
      await tester.tap(find.text('Upload Logo'));
      await tester.pumpAndSettle();
      expect(c.brand.value.logo, isNull);
      expect(
        tester.widget<HospitalLogo>(find.byType(HospitalLogo).last).bytes,
        picker.bytes,
      );
      await tester.tap(find.text('Save Hospital Settings'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<HospitalLogo>(find.byType(HospitalLogo).first).bytes,
        picker.bytes,
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('Logout'), findsNothing);
      final reopened = RegistryController(repo);
      await reopened.initialize();
      await reopened.refreshBrand();
      expect(reopened.brand.value.name, name.trim());
      expect(reopened.brand.value.logo, picker.bytes);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    },
  );
}
