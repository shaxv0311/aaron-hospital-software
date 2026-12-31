import 'dart:convert';

import '../../../branding.dart';
import '../../../brand_platform.dart';

import 'package:aaron_hospital_client/aaron_hospital_client.dart';
import 'package:get/get.dart';

import '../domain/repository.dart';

class RegistryController extends GetxController {
  RegistryController(this.repo) {
    if (repo is PublicBranding) {
      final cached = cachedBrand();
      if (cached != null) _publish(cached);
    }
  }
  final Registry repo;
  final brand = const HospitalBrand().obs;
  final loadingSettings = false.obs;
  int _brandVersion = 0;
  int _request = 0;

  void applySettings(HospitalEntry? item) {
    final data = item == null || item.content.isEmpty
        ? {}
        : jsonDecode(item.content) as Map;
    _publish(HospitalBrand.from({...data, 'name': item?.title}));
  }

  void _publish(HospitalBrand value) {
    _brandVersion++;
    brand.value = value;
    updateIcon(value);
  }

  Future<void> refreshBrand({bool fresh = false}) async {
    if (loadingSettings.value && !fresh) return;
    final request = ++_request;
    final version = _brandVersion;
    loadingSettings.value = true;
    try {
      final source = repo;

      if (fresh && source is PublicBranding) {
        (source as PublicBranding).invalidateSettings();
      }
      final rows = await repo.list('settings');
      if (request == _request && version == _brandVersion) {
        applySettings(rows.firstOrNull);
      }
    } catch (_) {
      // Keep the last successful branding when the server is unavailable.
    } finally {
      if (request == _request) loadingSettings.value = false;
    }
  }

  final patients = <Patient>[].obs, reports = <LabReport>[].obs;
  final busy = false.obs, error = ''.obs, query = ''.obs;

  final revision = 0.obs;
  final count = 0.obs;
  SessionRegistry? get session =>
      repo is SessionRegistry ? repo as SessionRegistry : null;
  Future<void> initialize() async {
    if (session == null) await execute(refreshData);
    await refreshBrand(fresh: true);
  }

  Future<void> refreshPage() async {
    if (session == null) return refreshData();
    session!.invalidate();
    refreshBrand();
    revision.value++;
  }

  Future<void> loadPatients() async {
    final list = await repo.patients();
    patients.assignAll(list);
  }

  bool exporting = false;
  Future<void> refreshData() async {
    final data = await LoadRegistry(repo)();
    patients.assignAll(data.$1);
    reports.assignAll(data.$2);
  }

  Future<bool> execute(Future<void> Function() action) async {
    if (busy.value) return false;
    busy.value = true;
    error.value = '';
    try {
      await action();
      return true;
    } catch (e) {
      if (e is ServerpodClientException && e.statusCode >= 500) {
        error.value = 'The server could not complete the request. Refresh to check for conflicting edits.';
      } else {
        error.value =
            'Request failed. Check the connection and refresh before retrying.';
      }
      return false;
    } finally {
      busy.value = false;
    }
  }
}

class RegistryBinding extends Bindings {
  final RegistryController repository;
  RegistryBinding(this.repository);
  @override
  void dependencies() {
    Get.put(repository, permanent: true);
  }
}
