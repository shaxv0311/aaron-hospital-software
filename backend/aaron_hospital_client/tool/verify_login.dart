import 'dart:io';
import 'dart:convert';
import 'package:aaron_hospital_client/aaron_hospital_client.dart';

class SessionKey implements ClientAuthKeyProvider {
  SessionKey(this.token);
  final String token;
  @override
  Future<String?> get authHeaderValue async => 'Bearer $token';
}

Future<void> main(List<String> args) async {
  if (Platform.environment['AARON_ISOLATED_TEST'] != '1')
    throw StateError('Requires disposable test database');
  final host = 'http://localhost:${int.parse(args.single)}/';
  final doctor = Client(host), lab = Client(host);
  final password = Platform.environment['TEST_SECRET']!;
  try {
    final clinician = await doctor.emailIdp.login(
      email: 'verification@doctor.aaron.invalid',
      password: password,
    );
    doctor.authKeyProvider = SessionKey(clinician.token);
    if (Platform.environment['AARON_RECHECK'] == '1') {
      final summary = (await doctor.records.list('discharges')).single;
      final saved = jsonDecode(summary.content);
      if (!summary.locked ||
          saved['rendered']['Diagnosis'] != 'Test for 3 days' ||
          saved['investigations'].single['value'] != '0') {
        throw StateError('Summary changed after restart');
      }
      final login = await lab.emailIdp.login(
        email: 'verification@lab.aaron.invalid',
        password: '${password}New',
      );
      lab.authKeyProvider = SessionKey(login.token);
      final persisted = (await lab.laboratory.reports()).single;
      if (jsonDecode(persisted.invoice!)['total'] != 50000 ||
          jsonDecode(persisted.history!).length != 1 ||
          jsonDecode(persisted.result).single['value'] != '4') {
        throw StateError('Bill or history changed after restart');
      }
      stdout.writeln('PostgreSQL and application restart checks passed.');
      return;
    }
    await doctor.doctor.configureLab('verification', '${password}Lab');
    final technician = await lab.emailIdp.login(
      email: 'verification@lab.aaron.invalid',
      password: '${password}Lab',
    );
    lab.authKeyProvider = SessionKey(technician.token);
    final p = await doctor.shared.savePatient(
      Patient(
        name: 'Synthetic',
        year: 2026,
        age: 1,
        unit: 'Months',
        sex: 'Other',
        mobile: '0000',
        address: '',
      ),
    );
    if (!(await lab.shared.patients()).any((v) => v.id == p.id))
      throw StateError('Patient missing');
    await lab.records.save(
      HospitalEntry(
        kind: 'catalog',
        title: 'Group',
        total: 50000,
        content:
            '[{"key":"test","name":"Test","range":"manual","unit":"unit","active":true}]',
      ),
    );
    final r = await lab.laboratory.saveReport(
      LabReport(
        patientId: p.id!,
        test: '',
        result: '[{"key":"test","value":"0"}]',
        date: DateTime.utc(2026, 5, 6),
        remarks: '',
        requestKey: 'verification',
      ),
    );
    if ((await doctor.doctor.reports()).isNotEmpty ||
        jsonDecode(r.invoice!)['total'] != 50000)
      throw StateError('Draft privacy or bill mismatch');
    final released = await lab.laboratory.saveReport(
      r.copyWith(released: true),
    );
    if ((await doctor.doctor.reports()).single.id != r.id)
      throw StateError('Missing shared release');
    final t = await doctor.records.save(
      HospitalEntry(
        kind: 'templates',
        title: 'Test',
        content: jsonEncode({
          'section': 'Diagnosis',
          'text': '{{Complaint}} for {{Duration}} days',
          'fields': ['Complaint', 'Duration'],
        }),
      ),
    );
    final template = jsonDecode(
      (await doctor.records.list('templates')).single.content,
    );
    final draft = await doctor.records.save(
      HospitalEntry(
        kind: 'discharges',
        patientId: p.id,
        title: 'Draft',
        content: jsonEncode({
          'from': '2026-05-06',
          'to': '2026-05-06',
          'texts': {
            'Diagnosis': template['text'],
            'Presenting Complaints': '',
            'On Examination': '',
            'Treatment Given': '',
            'Course of the Hospital': '',
            'Discharge Advice': '',
          },
          'selected': ['${released.id}:${released.revision}:test'],
          'values': {'Diagnosis:Complaint': 'Test', 'Diagnosis:Duration': '3'},
        }),
      ),
    );
    await doctor.records.save(draft.copyWith(locked: true));
    await doctor.records.remove(t.kind, t.id!, t.revision);
    await lab.laboratory.saveReport(
      released.copyWith(result: '[{"key":"test","value":"4"}]'),
    );
    await doctor.doctor.configureLab('verification', '${password}New');
    var denied = false;
    try {
      await lab.shared.patients();
    } catch (_) {
      denied = true;
    }
    if (!denied) throw StateError('Old session retained access');
    stdout.writeln(
      'Authenticated HTTP workflow passed including laboratory credential rotation.',
    );
  } finally {
    doctor.close();
    lab.close();
  }
}
