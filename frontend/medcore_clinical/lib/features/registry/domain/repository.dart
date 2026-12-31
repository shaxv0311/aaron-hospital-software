import 'package:aaron_hospital_client/aaron_hospital_client.dart';

abstract interface class PublicBranding {
  Future<Map<String, String>> publicBrand();
  void invalidateSettings();
}

abstract interface class LabAccountRegistry {
  Future<Map<String, String>> labLoginStatus();
}

abstract interface class Registry {
  Future<int> nextNumber(int year);
  Future<void> remove(HospitalEntry entry);
  Future<void> configureLab(String username, String password);
  Future<List<HospitalEntry>> list(String kind);
  Future<HospitalEntry> store(HospitalEntry entry);
  Future<void> login(String email, String password);
  Future<void> logout();
  Future<List<Patient>> patients();
  Future<void> deletePatient(Patient patient);
  Future<Patient> save(Patient patient);
  Future<List<LabReport>> reports();
}

class LoadRegistry {
  final Registry repository;
  LoadRegistry(this.repository);
  Future<(List<Patient>, List<LabReport>)> call() async {
    final data = await Future.wait<Object>([
      repository.patients(),
      repository.reports(),
    ]);
    return (data.first as List<Patient>, data.last as List<LabReport>);
  }
}

String number(Patient p) => '${p.serial.toString().padLeft(2, "0")}/${p.year}';

typedef DirectoryPage = DirectoryResult;
typedef PageQuery = (String, String, int, int?, int?, DateTime?, DateTime?);

abstract interface class SessionRegistry {
  Future<bool> restore();
  void invalidate();
  set onExpired(void Function()? callback);
  Future<DirectoryPage> directory(PageQuery query);
}
