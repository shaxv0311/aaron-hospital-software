import 'dart:convert';

import 'package:aaron_hospital_client/aaron_hospital_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../domain/repository.dart';

// Observe only final authorization failures, after Serverpod's own refresh.
class HospitalClient extends Client {
  HospitalClient(super.host)
    : super(connectionTimeout: const Duration(seconds: 12));
  void Function()? expired;
  @override
  Future<T> callServerEndpoint<T>(
    String endpoint,
    String method,
    Map<String, dynamic> args, {
    bool authenticated = true,
  }) async {
    final listener = expired;
    try {
      return await super.callServerEndpoint<T>(
        endpoint,
        method,
        args,
        authenticated: authenticated,
      );
    } on ServerpodClientException catch (e) {
      if (authenticated &&
          e.statusCode == 401 &&
          identical(listener, expired)) {
        listener?.call();
      }
      rethrow;
    }
  }
}

class ServerRegistry implements Registry, SessionRegistry, PublicBranding {
  @override
  Future<Map<String, String>> publicBrand() => client.branding.current();
  @override
  void invalidateSettings() => _reference.remove('settings');
  static const laboratory = true;
  @override
  set onExpired(void Function()? callback) => client.expired = callback;
  @override
  Future<bool> restore() async {
    await client.auth.restore();
    if (!client.auth.isAuthenticated) return false;
    try {
      final status = await client.auth.refreshAuthKey();
      if (status == RefreshAuthKeyResult.failedOther) {
        throw StateError('Connection failed');
      }
      if (status != RefreshAuthKeyResult.failedUnauthorized &&
          await client.shared.hasAccess(laboratory)) {
        return true;
      }
    } on ServerpodClientException catch (e) {
      if (e.statusCode != 401) rethrow;
    }
    await client.auth.updateSignedInUser(null);
    return false;
  }

  final _pages = <PageQuery, Future<DirectoryPage>>{};
  final _reference = <String, (DateTime, Future<List<HospitalEntry>>)>{};
  @override
  void invalidate() {
    _pages.clear();
    _reference.clear();
  }

  @override
  Future<DirectoryPage> directory(PageQuery q) => _pages.putIfAbsent(q, () {
    late final Future<DirectoryPage> request;
    request = client.shared
        .directory(laboratory, q.$1, q.$2, q.$3, q.$4, q.$5, q.$6, q.$7)
        .whenComplete(() {
          if (identical(_pages[q], request)) _pages.remove(q);
        });
    return request;
  });

  Future<T> _write<T>(Future<T> result) => result.whenComplete(invalidate);

  @override
  Future<void> moveTest(HospitalEntry source, HospitalEntry target, Map test) =>
      _write(client.laboratory.moveTest(source, target, jsonEncode(test)));
  final HospitalClient client;
  ServerRegistry(this.client);
  @override
  Future<int> nextNumber(int year) => client.shared.nextNumber(year);
  @override
  Future<void> remove(HospitalEntry e) =>
      _write(client.records.remove(e.kind, e.id!, e.revision));

  @override
  Future<List<HospitalEntry>> list(String kind) {
    if (kind == 'discharges') return client.records.list(kind);
    final hit = _reference[kind];
    final now = DateTime.now();
    if (hit != null && now.isBefore(hit.$1)) return hit.$2;
    late final Future<List<HospitalEntry>> pending;
    pending = client.records.list(kind).onError((Object e, StackTrace trace) {
      if (identical(_reference[kind]?.$2, pending)) _reference.remove(kind);
      Error.throwWithStackTrace(e, trace);
    });
    _reference[kind] = (now.add(const Duration(seconds: 30)), pending);
    return pending;
  }

  @override
  Future<HospitalEntry> store(HospitalEntry entry) =>
      _write(client.records.save(entry));
  @override
  Future<void> login(String email, String password) async {
    // Existing installations may use a full email for their shared login.
    final username = email.trim();
    final result = await client.emailIdp.login(
      email: username.contains('@')
          ? username
          : '${username.toLowerCase()}@lab.aaron.invalid',
      password: password,
    );
    await client.auth.updateSignedInUser(result);
    try {
      if (!await client.shared.hasAccess(laboratory)) {
        throw StateError('Access denied');
      }
    } catch (_) {
      await logout();
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    invalidate();
    if (!await client.auth.signOutDevice()) {
      throw StateError('Revocation unavailable');
    }
  }

  @override
  Future<List<Patient>> patients() => client.shared.patients();
  @override
  Future<void> deletePatient(Patient patient) =>
      _write(client.shared.deletePatient(patient.id!, patient.revision));
  @override
  Future<Patient> save(Patient patient) =>
      _write(client.shared.savePatient(patient));
  @override
  Future<List<LabReport>> reports() => client.laboratory.reports();
  @override
  Future<LabReport> submit(LabReport report) =>
      _write(client.laboratory.saveReport(report));
}
