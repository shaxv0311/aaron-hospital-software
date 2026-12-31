/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:serverpod/serverpod.dart' as _i1;
import '../auth/email_idp_endpoint.dart' as _i2;
import '../auth/jwt_refresh_endpoint.dart' as _i3;
import '../branding_endpoint.dart' as _i4;
import '../doctor_endpoint.dart' as _i5;
import '../greetings/greeting_endpoint.dart' as _i6;
import '../laboratory_endpoint.dart' as _i7;
import '../records_endpoint.dart' as _i8;
import '../shared_endpoint.dart' as _i9;
import 'package:aaron_hospital_server/src/generated/entry.dart' as _i10;
import 'package:aaron_hospital_server/src/generated/report.dart' as _i11;
import 'package:aaron_hospital_server/src/generated/patient.dart' as _i12;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _i13;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _i14;

class Endpoints extends _i1.EndpointDispatch {
  @override
  void initializeEndpoints(_i1.Server server) {
    var endpoints = <String, _i1.Endpoint>{
      'emailIdp': _i2.EmailIdpEndpoint()
        ..initialize(
          server,
          'emailIdp',
          null,
        ),
      'jwtRefresh': _i3.JwtRefreshEndpoint()
        ..initialize(
          server,
          'jwtRefresh',
          null,
        ),
      'branding': _i4.BrandingEndpoint()
        ..initialize(
          server,
          'branding',
          null,
        ),
      'doctor': _i5.DoctorEndpoint()
        ..initialize(
          server,
          'doctor',
          null,
        ),
      'greeting': _i6.GreetingEndpoint()
        ..initialize(
          server,
          'greeting',
          null,
        ),
      'laboratory': _i7.LaboratoryEndpoint()
        ..initialize(
          server,
          'laboratory',
          null,
        ),
      'records': _i8.RecordsEndpoint()
        ..initialize(
          server,
          'records',
          null,
        ),
      'shared': _i9.SharedEndpoint()
        ..initialize(
          server,
          'shared',
          null,
        ),
    };
    connectors['emailIdp'] = _i1.EndpointConnector(
      name: 'emailIdp',
      endpoint: endpoints['emailIdp']!,
      methodConnectors: {
        'login': _i1.MethodConnector(
          name: 'login',
          params: {
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'password': _i1.ParameterDescription(
              name: 'password',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint).login(
                session,
                email: params['email'],
                password: params['password'],
              ),
        ),
        'startRegistration': _i1.MethodConnector(
          name: 'startRegistration',
          params: {
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .startRegistration(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyRegistrationCode': _i1.MethodConnector(
          name: 'verifyRegistrationCode',
          params: {
            'accountRequestId': _i1.ParameterDescription(
              name: 'accountRequestId',
              type: _i1.getType<_i1.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _i1.ParameterDescription(
              name: 'verificationCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .verifyRegistrationCode(
                    session,
                    accountRequestId: params['accountRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishRegistration': _i1.MethodConnector(
          name: 'finishRegistration',
          params: {
            'registrationToken': _i1.ParameterDescription(
              name: 'registrationToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'password': _i1.ParameterDescription(
              name: 'password',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .finishRegistration(
                    session,
                    registrationToken: params['registrationToken'],
                    password: params['password'],
                  ),
        ),
        'startPasswordReset': _i1.MethodConnector(
          name: 'startPasswordReset',
          params: {
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .startPasswordReset(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyPasswordResetCode': _i1.MethodConnector(
          name: 'verifyPasswordResetCode',
          params: {
            'passwordResetRequestId': _i1.ParameterDescription(
              name: 'passwordResetRequestId',
              type: _i1.getType<_i1.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _i1.ParameterDescription(
              name: 'verificationCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .verifyPasswordResetCode(
                    session,
                    passwordResetRequestId: params['passwordResetRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishPasswordReset': _i1.MethodConnector(
          name: 'finishPasswordReset',
          params: {
            'finishPasswordResetToken': _i1.ParameterDescription(
              name: 'finishPasswordResetToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'newPassword': _i1.ParameterDescription(
              name: 'newPassword',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .finishPasswordReset(
                    session,
                    finishPasswordResetToken:
                        params['finishPasswordResetToken'],
                    newPassword: params['newPassword'],
                  ),
        ),
        'hasAccount': _i1.MethodConnector(
          name: 'hasAccount',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .hasAccount(session),
        ),
      },
    );
    connectors['jwtRefresh'] = _i1.EndpointConnector(
      name: 'jwtRefresh',
      endpoint: endpoints['jwtRefresh']!,
      methodConnectors: {
        'refreshAccessToken': _i1.MethodConnector(
          name: 'refreshAccessToken',
          params: {
            'refreshToken': _i1.ParameterDescription(
              name: 'refreshToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['jwtRefresh'] as _i3.JwtRefreshEndpoint)
                  .refreshAccessToken(
                    session,
                    refreshToken: params['refreshToken'],
                  ),
        ),
      },
    );
    connectors['branding'] = _i1.EndpointConnector(
      name: 'branding',
      endpoint: endpoints['branding']!,
      methodConnectors: {
        'current': _i1.MethodConnector(
          name: 'current',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['branding'] as _i4.BrandingEndpoint)
                  .current(session),
        ),
      },
    );
    connectors['doctor'] = _i1.EndpointConnector(
      name: 'doctor',
      endpoint: endpoints['doctor']!,
      methodConnectors: {
        'reports': _i1.MethodConnector(
          name: 'reports',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['doctor'] as _i5.DoctorEndpoint).reports(session),
        ),
        'labLoginStatus': _i1.MethodConnector(
          name: 'labLoginStatus',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['doctor'] as _i5.DoctorEndpoint)
                  .labLoginStatus(session),
        ),
        'configureLab': _i1.MethodConnector(
          name: 'configureLab',
          params: {
            'username': _i1.ParameterDescription(
              name: 'username',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'password': _i1.ParameterDescription(
              name: 'password',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['doctor'] as _i5.DoctorEndpoint).configureLab(
                    session,
                    params['username'],
                    params['password'],
                  ),
        ),
        'authorize': _i1.MethodConnector(
          name: 'authorize',
          params: {
            'doctor': _i1.ParameterDescription(
              name: 'doctor',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'lab': _i1.ParameterDescription(
              name: 'lab',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['doctor'] as _i5.DoctorEndpoint).authorize(
                session,
                doctor: params['doctor'],
                lab: params['lab'],
              ),
        ),
      },
    );
    connectors['greeting'] = _i1.EndpointConnector(
      name: 'greeting',
      endpoint: endpoints['greeting']!,
      methodConnectors: {
        'hello': _i1.MethodConnector(
          name: 'hello',
          params: {
            'name': _i1.ParameterDescription(
              name: 'name',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['greeting'] as _i6.GreetingEndpoint).hello(
                session,
                params['name'],
              ),
        ),
      },
    );
    connectors['laboratory'] = _i1.EndpointConnector(
      name: 'laboratory',
      endpoint: endpoints['laboratory']!,
      methodConnectors: {
        'moveTest': _i1.MethodConnector(
          name: 'moveTest',
          params: {
            'source': _i1.ParameterDescription(
              name: 'source',
              type: _i1.getType<_i10.HospitalEntry>(),
              nullable: false,
            ),
            'target': _i1.ParameterDescription(
              name: 'target',
              type: _i1.getType<_i10.HospitalEntry>(),
              nullable: false,
            ),
            'content': _i1.ParameterDescription(
              name: 'content',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['laboratory'] as _i7.LaboratoryEndpoint).moveTest(
                    session,
                    params['source'],
                    params['target'],
                    params['content'],
                  ),
        ),
        'reports': _i1.MethodConnector(
          name: 'reports',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['laboratory'] as _i7.LaboratoryEndpoint)
                  .reports(session),
        ),
        'saveReport': _i1.MethodConnector(
          name: 'saveReport',
          params: {
            'report': _i1.ParameterDescription(
              name: 'report',
              type: _i1.getType<_i11.LabReport>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['laboratory'] as _i7.LaboratoryEndpoint)
                  .saveReport(
                    session,
                    params['report'],
                  ),
        ),
        'authorize': _i1.MethodConnector(
          name: 'authorize',
          params: {
            'doctor': _i1.ParameterDescription(
              name: 'doctor',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'lab': _i1.ParameterDescription(
              name: 'lab',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['laboratory'] as _i7.LaboratoryEndpoint).authorize(
                    session,
                    doctor: params['doctor'],
                    lab: params['lab'],
                  ),
        ),
      },
    );
    connectors['records'] = _i1.EndpointConnector(
      name: 'records',
      endpoint: endpoints['records']!,
      methodConnectors: {
        'list': _i1.MethodConnector(
          name: 'list',
          params: {
            'kind': _i1.ParameterDescription(
              name: 'kind',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['records'] as _i8.RecordsEndpoint).list(
                session,
                params['kind'],
              ),
        ),
        'remove': _i1.MethodConnector(
          name: 'remove',
          params: {
            'kind': _i1.ParameterDescription(
              name: 'kind',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'id': _i1.ParameterDescription(
              name: 'id',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'revision': _i1.ParameterDescription(
              name: 'revision',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['records'] as _i8.RecordsEndpoint).remove(
                session,
                params['kind'],
                params['id'],
                params['revision'],
              ),
        ),
        'save': _i1.MethodConnector(
          name: 'save',
          params: {
            'entry': _i1.ParameterDescription(
              name: 'entry',
              type: _i1.getType<_i10.HospitalEntry>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['records'] as _i8.RecordsEndpoint).save(
                session,
                params['entry'],
              ),
        ),
        'authorize': _i1.MethodConnector(
          name: 'authorize',
          params: {
            'doctor': _i1.ParameterDescription(
              name: 'doctor',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'lab': _i1.ParameterDescription(
              name: 'lab',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['records'] as _i8.RecordsEndpoint).authorize(
                    session,
                    doctor: params['doctor'],
                    lab: params['lab'],
                  ),
        ),
      },
    );
    connectors['shared'] = _i1.EndpointConnector(
      name: 'shared',
      endpoint: endpoints['shared']!,
      methodConnectors: {
        'hasAccess': _i1.MethodConnector(
          name: 'hasAccess',
          params: {
            'laboratory': _i1.ParameterDescription(
              name: 'laboratory',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['shared'] as _i9.SharedEndpoint).hasAccess(
                session,
                params['laboratory'],
              ),
        ),
        'directory': _i1.MethodConnector(
          name: 'directory',
          params: {
            'laboratory': _i1.ParameterDescription(
              name: 'laboratory',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'kind': _i1.ParameterDescription(
              name: 'kind',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'search': _i1.ParameterDescription(
              name: 'search',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'offset': _i1.ParameterDescription(
              name: 'offset',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'patientId': _i1.ParameterDescription(
              name: 'patientId',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
            'reportId': _i1.ParameterDescription(
              name: 'reportId',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
            'start': _i1.ParameterDescription(
              name: 'start',
              type: _i1.getType<DateTime?>(),
              nullable: true,
            ),
            'end': _i1.ParameterDescription(
              name: 'end',
              type: _i1.getType<DateTime?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['shared'] as _i9.SharedEndpoint).directory(
                session,
                params['laboratory'],
                params['kind'],
                params['search'],
                params['offset'],
                params['patientId'],
                params['reportId'],
                params['start'],
                params['end'],
              ),
        ),
        'patients': _i1.MethodConnector(
          name: 'patients',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['shared'] as _i9.SharedEndpoint).patients(session),
        ),
        'deletePatient': _i1.MethodConnector(
          name: 'deletePatient',
          params: {
            'id': _i1.ParameterDescription(
              name: 'id',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'revision': _i1.ParameterDescription(
              name: 'revision',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['shared'] as _i9.SharedEndpoint).deletePatient(
                    session,
                    params['id'],
                    params['revision'],
                  ),
        ),
        'nextNumber': _i1.MethodConnector(
          name: 'nextNumber',
          params: {
            'year': _i1.ParameterDescription(
              name: 'year',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['shared'] as _i9.SharedEndpoint).nextNumber(
                session,
                params['year'],
              ),
        ),
        'savePatient': _i1.MethodConnector(
          name: 'savePatient',
          params: {
            'input': _i1.ParameterDescription(
              name: 'input',
              type: _i1.getType<_i12.Patient>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['shared'] as _i9.SharedEndpoint).savePatient(
                    session,
                    params['input'],
                  ),
        ),
        'authorize': _i1.MethodConnector(
          name: 'authorize',
          params: {
            'doctor': _i1.ParameterDescription(
              name: 'doctor',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'lab': _i1.ParameterDescription(
              name: 'lab',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['shared'] as _i9.SharedEndpoint).authorize(
                session,
                doctor: params['doctor'],
                lab: params['lab'],
              ),
        ),
      },
    );
    modules['serverpod_auth_idp'] = _i13.Endpoints()
      ..initializeEndpoints(server);
    modules['serverpod_auth_core'] = _i14.Endpoints()
      ..initializeEndpoints(server);
  }
}
