import 'package:aaron_hospital_client/aaron_hospital_client.dart';

import '../domain/repository.dart';

class ServerRegistry
    implements Registry, SessionRegistry, PublicBranding, LabAccountRegistry {
  @override
  Future<Map<String, String>> publicBrand() => client.branding.current();
  @override
  void invalidateSettings() => _reference.remove('settings');
  static const laboratory = false;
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

  final Client client;
  ServerRegistry(this.client);
  @override
  Future<int> nextNumber(int year) => client.shared.nextNumber(year);
  @override
  Future<void> remove(HospitalEntry e) =>
      _write(client.records.remove(e.kind, e.id!, e.revision));
  @override
  Future<Map<String, String>> labLoginStatus() =>
      client.doctor.labLoginStatus();
  @override
  Future<void> configureLab(String username, String password) =>
      client.doctor.configureLab(username, password);
  @override
  Future<List<HospitalEntry>> list(String kind) {
    if (kind == 'discharges' || kind == 'doctors') {
      return client.records.list(kind);
    }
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
  Future<List<Patient>> patients() => client.shared.patients();
  @override
  Future<void> deletePatient(Patient patient) =>
      _write(client.shared.deletePatient(patient.id!, patient.revision));
  @override
  Future<Patient> save(Patient patient) =>
      _write(client.shared.savePatient(patient));
  @override
  Future<List<LabReport>> reports() => client.doctor.reports();
}
