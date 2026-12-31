import 'dart:convert';
import 'dart:io';
import 'package:aaron_hospital_server/src/access.dart';
import 'package:crypto/crypto.dart';
import 'package:serverpod/serverpod.dart' show Scope;
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';
import 'package:test/test.dart';
import 'package:aaron_hospital_server/src/generated/protocol.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Hospital', (builder, api) {
    test(
      'Clinical access requires local development or the private gateway',
      () async {
        final token = 'clinical-${'a' * 64}';
        bool allowed(
          String mode,
          String address,
          String value, {
          String? origin,
          String? digest,
        }) => trustedClinicalRequest(
          mode: mode,
          peer: InternetAddress(address),
          url: Uri.parse('http://localhost:8080/shared'),
          origin: origin,
          token: value,
          gatewayDigest:
              digest ?? sha256.convert(utf8.encode(token)).toString(),
        );
        expect(allowed('development', '127.0.0.1', 'clinical-local'), isTrue);
        expect(
          allowed(
            'development',
            '::1',
            'clinical-local',
            origin: 'https://other.invalid',
          ),
          isFalse,
        );
        expect(allowed('development', '192.0.2.1', 'clinical-local'), isFalse);
        expect(allowed('production', '127.0.0.1', 'clinical-local'), isFalse);
        expect(allowed('production', '192.0.2.1', token), isFalse);
        expect(allowed('production', '127.0.0.1', token, digest: ''), isFalse);
        expect(allowed('production', '127.0.0.1', token), isTrue);
        await expectLater(api.shared.patients(builder), throwsA(anything));
        await expectLater(
          api.doctor.configureLab(builder, 'blocked', 'BlockedUser1!'),
          throwsA(anything),
        );
      },
    );
    test('One patient, restricted draft and immutable release', () async {
      final session = builder.build();
      try {
        for (final role in ['doctor', 'lab']) {
          await Staff.db.insertRow(
            session,
            Staff(identity: role, doctor: role == 'doctor', lab: role == 'lab'),
          );
        }
      } finally {
        await session.close();
      }
      final doctor = builder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(
          'clinical-network',
          {const Scope('hospital.clinical')},
        ),
      );
      final lab = builder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo('lab', {}),
      );
      await expectLater(api.shared.patients(builder), throwsA(anything));
      await expectLater(api.records.list(lab, 'discharges'), throwsA(anything));
      await expectLater(api.records.list(doctor, 'catalog'), throwsA(anything));
      await expectLater(
        api.records.save(
          lab,
          HospitalEntry(
            kind: 'settings',
            title: 'Synthetic',
            content: '{"logo":"invalid"}',
          ),
        ),
        throwsA(anything),
      );
      final patient = await api.shared.savePatient(
        doctor,
        Patient(
          name: 'Test',
          age: 1,
          unit: 'Days',
          sex: 'Other',
          mobile: '',
          address: '',
          year: 0,
        ),
      );
      expect((await api.shared.patients(lab)).single.id, patient.id);
      expect(await api.shared.hasAccess(doctor, false), isTrue);
      expect(await api.shared.hasAccess(doctor, true), isFalse);
      expect(await api.shared.hasAccess(lab, true), isTrue);
      await expectLater(
        api.shared.directory(
          doctor,
          true,
          'patients',
          '',
          0,
          null,
          null,
          null,
          null,
        ),
        throwsA(anything),
      );
      final page = await api.shared.directory(
        lab,
        true,
        'patients',
        'Test',
        0,
        null,
        null,
        null,
        null,
      );
      expect(page.patients.single.id, patient.id);
      expect(page.total, 1);
      final updated = await api.shared.savePatient(
        lab,
        patient.copyWith(name: 'Updated'),
      );
      expect((await api.shared.patients(doctor)).single.name, updated.name);
      await expectLater(
        api.shared.savePatient(doctor, patient),
        throwsA(anything),
      );
      await expectLater(api.records.list(doctor, 'bills'), throwsA(anything));
      await expectLater(api.records.list(lab, 'templates'), throwsA(anything));
      await api.records.save(
        lab,
        HospitalEntry(kind: 'settings', title: 'Test hospital', content: ''),
      );
      expect(
        (await api.records.list(doctor, 'settings')).single.title,
        'Test hospital',
      );
      await api.records.save(
        doctor,
        (await api.records.list(doctor, 'settings')).single.copyWith(
          title: 'Synthetic',
          content: '{"header":"Verification"}',
        ),
      );
      expect(
        (await api.records.list(lab, 'settings')).single.title,
        'Synthetic',
      );
      expect(patient.serial, 1);
      await expectLater(
        api.shared.savePatient(lab, patient.copyWith(id: null)),
        throwsA(anything),
      );
      final next = await api.shared.savePatient(
        lab,
        patient.copyWith(id: null, serial: 0, year: patient.year + 1),
      );
      expect(next.serial, 1);
      await api.shared.deletePatient(lab, next.id!, next.revision);
      expect(
        (await api.shared.directory(
          doctor,
          false,
          'patients',
          '',
          0,
          next.id,
          null,
          null,
          null,
        )).patients,
        isEmpty,
      );
      expect(await api.shared.nextNumber(doctor, patient.year), 2);
      final cat = await api.records.save(
        lab,
        HospitalEntry(
          kind: 'catalog',
          title: 'Group',
          total: 50000,
          content: jsonEncode([
            for (final k in ['a', 'b'])
              {
                'key': k,
                'name': k,
                'active': true,
                'range': 'written',
                'unit': 'unit',
              },
          ]),
        ),
      );
      final draft = await api.laboratory.saveReport(
        lab,
        LabReport(
          patientId: patient.id!,
          test: 'Test',
          requestKey: 'request-1',
          result:
              '[{"key":"a","value":"0","unit":"mg","range":"0 \\u2013 11.0"},{"key":"b","value":"text"}]',
          remarks: '',
          date: DateTime.now().toUtc(),
        ),
      );
      expect(await api.doctor.reports(doctor), isEmpty);
      expect(jsonDecode(draft.invoice!)['total'], 50000);
      expect(jsonDecode(draft.result)[0]['range'], '0 \u2013 11.0');
      expect(jsonDecode(draft.result)[0]['unit'], 'mg');
      expect(jsonDecode(draft.result)[1]['range'], 'written');
      await expectLater(
        api.laboratory.saveReport(
          lab,
          draft.copyWith(
            result:
                '[{"key":"a","value":"0","range":"3 - 1"},{"key":"b","value":"text"}]',
          ),
        ),
        throwsA(anything),
      );
      expect(
        (await api.laboratory.saveReport(lab, draft.copyWith(id: null))).id,
        draft.id,
      );
      await api.records.save(lab, cat.copyWith(total: 120000));
      await expectLater(
        api.laboratory.saveReport(doctor, draft),
        throwsA(anything),
      );
      final released = await api.laboratory.saveReport(
        lab,
        draft.copyWith(released: true),
      );
      expect((await api.doctor.reports(doctor)).single.id, draft.id);
      expect(jsonDecode(released.invoice!)['total'], 50000);
      final template = await api.records.save(
        doctor,
        HospitalEntry(
          kind: 'templates',
          title: 'Test',
          content: jsonEncode({
            'section': 'Diagnosis',
            'text': '{{Name}} for {{Duration}}',
          }),
        ),
      );
      await expectLater(api.records.list(lab, 'doctors'), throwsA(anything));
      final added = await api.records.save(
        doctor,
        HospitalEntry(
          kind: 'doctors',
          title: 'Synthetic',
          content: '',
          qualification: 'MBBS',
          specialization: null,
          registrationNumber: 'TEST-1',
          mobile: '',
          address: 'Test',
        ),
      );
      expect((await api.records.list(doctor, 'doctors')).single.id, added.id);
      final edited = await api.records.save(
        doctor,
        added.copyWith(title: 'Test Doctor'),
      );
      final data = {
        'doctorRevision': edited.revision,
        'texts': {
          'Diagnosis': '{{Name}} for {{Duration}}',
          'Presenting Complaints': '',
          'On Examination': '',
          'Treatment Given': '',
          'Course of the Hospital': '',
          'Discharge Advice': '',
        },
        'values': {'Diagnosis:Name': 'Test', 'Diagnosis:Duration': 'two days'},
        'from': released.date.toIso8601String().substring(0, 10),
        'to': released.date.toIso8601String().substring(0, 10),
        'selected': ['${released.id}:${released.revision}:a'],
      };
      final summary = await api.records.save(
        doctor,
        HospitalEntry(
          kind: 'discharges',
          doctorId: edited.id,
          ipNumber: 'IP-42',
          summaryLocal: '2026-05-06T10:30:00',
          title: 'Draft',
          patientId: patient.id,
          content: jsonEncode(data),
        ),
      );
      expect(summary.doctorIds, [edited.id]);
      expect(
        jsonDecode(summary.content)['signature'],
        'Dr. Test Doctor\nMBBS\nTEST-1',
      );
      final second = await api.records.save(
        doctor,
        added.copyWith(
          id: null,
          title: 'Dr. Dr. Second',
          registrationNumber: 'TEST-2',
          qualification: 'MD',
        ),
      );
      final multi = summary.copyWith(
        doctorIds: [edited.id!, second.id!],
        content: jsonEncode({
          ...data,
          'doctorRevisions': {
            '${edited.id}': edited.revision,
            '${second.id}': second.revision,
          },
          'consultants': [
            {'name': 'Untrusted'},
          ],
        }),
      );
      await expectLater(
        api.records.save(
          doctor,
          multi.copyWith(doctorIds: [edited.id!, edited.id!]),
        ),
        throwsA(anything),
      );
      final locked = await api.records.save(
        doctor,
        multi.copyWith(locked: true),
      );
      await api.records.remove(doctor, 'doctors', second.id!, second.revision);
      await api.records.remove(doctor, 'doctors', edited.id!, edited.revision);
      expect(await api.records.list(doctor, 'doctors'), isEmpty);
      final snapshot = jsonDecode(
        (await api.records.list(doctor, 'discharges')).single.content,
      );
      expect(snapshot['signature'], 'Dr. Test Doctor\nMBBS\nTEST-1');
      expect(locked.doctorIds, [edited.id, second.id]);
      expect(snapshot['consultants'][0]['name'], 'Test Doctor');
      expect(snapshot['consultants'][1]['registrationNumber'], 'TEST-2');
      expect(snapshot['consultants'][1]['qualification'], 'MD');
      expect(snapshot['ipNumber'], 'IP-42');
      expect(snapshot['summaryLocal'], '2026-05-06T10:30:00');
      expect(locked.title, 'Test for two days');
      await api.records.remove(
        doctor,
        'templates',
        template.id!,
        template.revision,
      );
      final correction = await api.laboratory.saveReport(
        lab,
        released.copyWith(
          result: '[{"key":"a","value":"4"},{"key":"b","value":"text"}]',
        ),
      );
      expect(jsonDecode(correction.history!), hasLength(1));
      expect((await api.doctor.reports(doctor)).single.id, draft.id);
      expect(
        jsonDecode(
          (await api.records.list(doctor, 'discharges')).single.content,
        )['investigations'][0]['value'],
        '0',
      );
      await expectLater(api.records.save(doctor, locked), throwsA(anything));
      await api.shared.deletePatient(doctor, updated.id!, updated.revision);
      for (final (session, isLab) in [(doctor, false), (lab, true)]) {
        expect(await api.shared.patients(session), isEmpty);
        expect(
          (await api.shared.directory(
            session,
            isLab,
            'patients',
            '',
            0,
            null,
            null,
            null,
            null,
          )).total,
          0,
        );
        final history = await api.shared.directory(
          session,
          isLab,
          'reports',
          '',
          0,
          null,
          null,
          null,
          null,
        );
        expect(history.patients.single.archived, isTrue);
        expect(history.reports.single.id, draft.id);
      }
      expect(
        (await api.shared.directory(
          lab,
          true,
          'bills',
          '',
          0,
          null,
          null,
          null,
          null,
        )).reports.single.invoice,
        released.invoice,
      );
      expect(
        (await api.records.list(doctor, 'discharges')).single.content,
        locked.content,
      );
      await expectLater(
        api.shared.savePatient(lab, updated),
        throwsA(anything),
      );
      await expectLater(
        api.laboratory.saveReport(lab, released),
        throwsA(anything),
      );
    });
  });

  withServerpod(
    'Hospital laboratory login',
    rollbackDatabase: RollbackDatabase.disabled,
    (builder, api) {
      Future<void> cleanLabState() async {
        final session = builder.build();
        try {
          await session.db.unsafeExecute(
            "DELETE FROM hospital_staff WHERE identity = 'doctor' OR lab = true",
          );
          await session.db.unsafeExecute(
            'DELETE FROM serverpod_auth_idp_email_account '
            "WHERE email LIKE '%@lab.aaron.invalid'",
          );
          await session.db.unsafeExecute(
            'DELETE FROM serverpod_auth_idp_rate_limited_request_attempt',
          );
        } finally {
          await session.close();
        }
      }

      test(
        'Laboratory login status, username-only update, and password reset',
        () async {
          try {
            AuthServices.instance;
          } catch (_) {
            AuthServices.set(
              tokenManagerBuilders: [JwtConfigFromPasswords()],
              identityProviderBuilders: [
                EmailIdpConfigFromPasswords(
                  passwordValidationFunction: (password) =>
                      password.trim() == password && password.length >= 6,
                ),
              ],
            );
          }
          await cleanLabState();
          try {
            final doctor = builder.copyWith(
              authentication: AuthenticationOverride.authenticationInfo(
                'clinical-network',
                {const Scope('hospital.clinical')},
              ),
            );
            final lab = builder.copyWith(
              authentication: AuthenticationOverride.authenticationInfo(
                'lab',
                {},
              ),
            );

            // Ensure lab/unauthenticated callers cannot read or change lab credentials.
            await expectLater(
              api.doctor.labLoginStatus(builder),
              throwsA(anything),
            );
            await expectLater(
              api.doctor.labLoginStatus(lab),
              throwsA(anything),
            );
            await expectLater(
              api.doctor.configureLab(lab, 'baduser', 'SecretPass1!'),
              throwsA(anything),
            );

            // A legacy doctor password must not grant clinical access.
            final session = builder.build();
            try {
              await Staff.db.insertRow(
                session,
                Staff(identity: 'doctor', doctor: true, lab: false),
              );
            } finally {
              await session.close();
            }

            final legacy = builder.copyWith(
              authentication: AuthenticationOverride.authenticationInfo(
                'doctor',
                {},
              ),
            );
            expect(await api.shared.hasAccess(legacy, false), isFalse);
            await expectLater(api.shared.patients(legacy), throwsA(anything));
            await expectLater(
              api.doctor.configureLab(legacy, 'blocked', 'BlockedUser1!'),
              throwsA(anything),
            );
            // First-time setup requires a non-empty password.
            await expectLater(
              api.doctor.configureLab(doctor, 'lab.initial', ''),
              throwsA(anything),
            );

            // Initial configure sets username + password and reports username cleanly without hashes.
            await api.doctor.configureLab(
              doctor,
              'lab.initial',
              'InitialSecret1!',
            );
            final status1 = await api.doctor.labLoginStatus(doctor);
            expect(status1['username'], 'lab.initial');
            expect(status1.keys, ['username']);

            // Username-only update retains existing password and updates login email.
            await api.doctor.configureLab(doctor, 'lab.renamed', '');
            final status2 = await api.doctor.labLoginStatus(doctor);
            expect(status2['username'], 'lab.renamed');

            // Renamed account signs in with original password.
            final login1 = await api.emailIdp.login(
              builder,
              email: 'lab.renamed@lab.aaron.invalid',
              password: 'InitialSecret1!',
            );
            expect(login1.token, isNotEmpty);

            // Updating password changes credential and invalidates old password.
            await api.doctor.configureLab(
              doctor,
              'lab.renamed',
              'RotatedSecret2!',
            );
            final login2 = await api.emailIdp.login(
              builder,
              email: 'lab.renamed@lab.aaron.invalid',
              password: 'RotatedSecret2!',
            );
            expect(login2.token, isNotEmpty);
            await expectLater(
              api.emailIdp.login(
                builder,
                email: 'lab.renamed@lab.aaron.invalid',
                password: 'InitialSecret1!',
              ),
              throwsA(anything),
            );
          } finally {
            await cleanLabState();
          }
        },
      );
    },
  );
}
