import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart' show RefreshToken;

import 'generated/protocol.dart';

const _clinicalScope = Scope('hospital.clinical');
const _localhost = {'localhost', '127.0.0.1', '::1'};

bool trustedClinicalRequest({
  required String mode,
  required InternetAddress peer,
  required Uri url,
  required String? origin,
  required String token,
  required String gatewayDigest,
}) {
  // Trust the TCP peer only. Forwarded headers are client-controlled.
  if (!peer.isLoopback && peer.address != '::ffff:127.0.0.1') return false;
  if (mode == 'development') {
    if (token != 'clinical-local' || !_localhost.contains(url.host)) {
      return false;
    }
    if (origin == null) return true;
    final source = Uri.tryParse(origin);
    return source != null &&
        const {'http', 'https'}.contains(source.scheme) &&
        _localhost.contains(source.host);
  }
  return RegExp(r'^clinical-[0-9a-f]{64}$').hasMatch(token) &&
      sha256.convert(utf8.encode(token)).toString() == gatewayDigest;
}

void configureClinicalNetwork(Serverpod pod, AuthenticationHandler fallback) {
  final digest = Platform.environment['AARON_CLINICAL_GATEWAY_SHA256'] ?? '';
  if (pod.runMode == 'development') {
    pod.server.addMiddleware(
      (next) => (request) {
        if (request.headers.containsKey('authorization') ||
            !const {
              '/shared',
              '/doctor',
              '/records',
            }.contains(request.url.path)) {
          return next(request);
        }
        // Serverpod requires a principal. The handler below checks the actual
        // connection before assigning one, even for client-supplied headers.
        return next(
          request.copyWith(
            headers: request.headers.transform((h) {
              h['authorization'] = ['Bearer clinical-local'];
            }),
          ),
        );
      },
    );
  }
  pod.authenticationHandler = (session, token) async {
    if (!token.startsWith('clinical-')) {
      final jwt = await fallback(session, token);
      if (jwt == null) return null;
      // Serverpod JWTs otherwise remain valid until expiry after a password reset.
      final active = await RefreshToken.db.findById(
        session,
        UuidValue.fromString(jwt.authId),
      );
      return active?.authUserId.toString() == jwt.userIdentifier ? jwt : null;
    }
    final request = session.request;
    if (request == null) return null;
    final origins = request.headers['origin'];
    if (origins != null && origins.length != 1) return null;
    if (!trustedClinicalRequest(
      mode: session.server.runMode,
      peer: InternetAddress.fromRawAddress(
        request.connectionInfo.remote.address.bytes,
      ),
      url: request.url,
      origin: origins?.single,
      token: token,
      gatewayDigest: digest,
    )) {
      return null;
    }
    return AuthenticationInfo('clinical-network', {
      _clinicalScope,
    }, authId: 'clinical-network');
  };
}

Future<bool> hospitalAccess(
  Session s, {
  bool doctor = false,
  bool lab = false,
}) async {
  final auth = s.authenticated;
  if (auth == null) return false;
  if (auth.userIdentifier == 'clinical-network' &&
      auth.scopes.contains(_clinicalScope)) {
    return !lab;
  }
  if (doctor) return false;
  // Only the shared laboratory identity can use lab and shared endpoints.
  final primary = await Staff.db.findFirstRow(
    s,
    where: (t) => t.lab.equals(true),
    orderBy: (t) => t.id,
    orderDescending: true,
  );
  return primary != null &&
      !primary.doctor &&
      primary.identity == auth.userIdentifier;
}

abstract class HospitalEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<void> authorize(
    Session s, {
    bool doctor = false,
    bool lab = false,
  }) async {
    if (!await hospitalAccess(s, doctor: doctor, lab: lab)) {
      throw StateError('Access denied');
    }
  }
}
