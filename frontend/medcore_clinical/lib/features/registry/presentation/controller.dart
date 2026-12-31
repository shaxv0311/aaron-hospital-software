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
      if (authorized) {
        if (fresh && source is PublicBranding) {
          (source as PublicBranding).invalidateSettings();
        }
        final rows = await repo.list('settings');
        if (request == _request && version == _brandVersion) {
          applySettings(rows.firstOrNull);
        }
      } else if (source is PublicBranding) {
        final data = await (source as PublicBranding).publicBrand();
        if (request == _request && version == _brandVersion) {
          _publish(HospitalBrand.from(data));
        }
      }
    } catch (_) {
      // Keep the last successful branding when the server is unavailable.
    } finally {
      if (request == _request) loadingSettings.value = false;
    }
  }

  final patients = <Patient>[].obs, reports = <LabReport>[].obs;
  final busy = false.obs, error = ''.obs, query = ''.obs;
  int epoch = 0;
  bool authorized = false;
  final revision = 0.obs;
  final count = 0.obs;
  SessionRegistry? get session =>
      repo is SessionRegistry ? repo as SessionRegistry : null;
  Future<bool>? _startup;
  Future<bool> initialize() => _startup ??= _restore();
  Future<bool> _restore() async {
    try {
      if (await session?.restore() == true) {
        _accept();
      } else {
        refreshBrand();
      }
      return authorized;
    } catch (_) {
      _startup = null;
      rethrow;
    }
  }

  void _accept() {
    authorized = true;
    refreshBrand(fresh: true);
    final generation = epoch;
    session?.onExpired = () {
      if (authorized && epoch == generation) logout(expired: true);
    };
  }

  Future<void> signIn(String email, String password) async {
    await repo.login(email, password);
    if (session == null) {
      await refreshData();
    } else {
      _accept();
    }
  }

  Future<void> refreshPage() async {
    if (session == null) return refreshData();
    session!.invalidate();
    refreshBrand();
    revision.value++;
  }

  Future<void> loadPatients() async {
    final key = epoch;
    final list = await repo.patients();
    if (key == epoch) patients.assignAll(list);
  }

  bool exporting = false;
  Future<void> refreshData() async {
    final key = epoch;
    final data = await LoadRegistry(repo)();
    if (key != epoch) return;
    patients.assignAll(data.$1);
    reports.assignAll(data.$2);
    _accept();
  }

  Future<bool> execute(
    Future<void> Function() action, {
    bool login = false,
  }) async {
    if (busy.value) return false;
    final generation = epoch;
    busy.value = true;
    error.value = '';
    try {
      await action();
      return generation == epoch;
    } catch (e) {
      if (generation != epoch) return false;
      if (e is ServerpodClientException && e.statusCode == 401 && authorized) {
        await logout();
        error.value = 'Your session expired. Sign in again.';
      } else if (e is ServerpodClientException && e.statusCode >= 500) {
        error.value = 'The server could not complete the request. Refresh to check for conflicting edits.';
      } else if (login) {
        error.value = 'Sign-in failed. Check your credentials, application access and connection.';
      } else {
        error.value =
            'Request failed. Check the connection and refresh before retrying.';
      }
      return false;
    } finally {
      if (generation == epoch) busy.value = false;
    }
  }

  Future<void> logout({bool expired = false}) async {
    if (!authorized) return;
    session?.onExpired = null;
    busy.value = true;
    count.value = 0;
    epoch++;
    authorized = false;
    patients.clear();
    reports.clear();
    query.value = '';
    error.value = '';
    Get.offAllNamed('/login');
    try {
      await repo.logout();
    } catch (_) {
      error.value = 'Session revocation failed. Check connection.';
    } finally {
      if (expired) error.value = 'Your session expired. Sign in again.';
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
