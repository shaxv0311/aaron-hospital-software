import 'dart:io';

import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';
import 'package:serverpod/serverpod.dart';
import 'generated/protocol.dart';
import 'access.dart';

class DoctorEndpoint extends HospitalEndpoint {
  static const _labEmailDomain = '@lab.aaron.invalid';
  static final _usernamePattern = RegExp(r'^[a-zA-Z0-9._-]{2,64}$');

  Future<List<LabReport>> reports(Session s) async {
    await authorize(s, doctor: true);
    final rows = await LabReport.db.find(
      s,
      where: (t) => t.released.equals(true),
      orderBy: (t) => t.date,
      orderDescending: true,
    );
    for (final r in rows) {
      r.invoice = null;
      r.requestKey = null;
    }
    return rows;
  }

  /// Returns the current laboratory login username and, only when securely
  /// configured on the server and still matching the un-changed initial hash,
  /// the initial setup password. Never exposes password hashes.
  Future<Map<String, String>> labLoginStatus(Session s) async {
    await authorize(s, doctor: true);
    final staff = await Staff.db.findFirstRow(
      s,
      where: (t) => t.lab.equals(true),
      orderBy: (t) => t.id,
      orderDescending: true,
    );
    final configuredUser = Platform.environment['AARON_INITIAL_LAB_USERNAME']
        ?.trim()
        .toLowerCase();
    final configuredPass =
        s.passwords['initialLabPassword'] ??
        Platform.environment['AARON_INITIAL_LAB_PASSWORD'];

    if (staff == null) {
      final initialUser = configuredUser ?? '';
      return {
        'username': initialUser,
        if (initialUser.isNotEmpty &&
            configuredPass != null &&
            configuredPass.isNotEmpty)
          'initialPassword': configuredPass,
      };
    }

    UuidValue? authUserId;
    try {
      authUserId = UuidValue.fromString(staff.identity);
    } catch (_) {
      authUserId = null;
    }
    final account = authUserId == null
        ? null
        : await EmailAccount.db.findFirstRow(
            s,
            where: (t) => t.authUserId.equals(authUserId!),
          );
    if (account == null) {
      return {'username': configuredUser ?? ''};
    }

    final email = account.email;
    final username = email.endsWith(_labEmailDomain)
        ? email.substring(0, email.length - _labEmailDomain.length)
        : email;

    String? initialPassword;
    if (configuredPass != null && configuredPass.isNotEmpty) {
      final auth = AuthServices.instance;
      final stillInitial = await auth.emailIdp.utils.hashUtil
          .validateHashFromString(
            secret: configuredPass,
            hashString: account.passwordHash,
          );
      if (stillInitial) {
        initialPassword = configuredPass;
      }
    }

    return {
      'username': username,
      'initialPassword': ?initialPassword,
    };
  }

  Future<void> configureLab(Session s, String username, String password) async {
    await authorize(s, doctor: true);
    final trimmedUsername = username.trim();
    final minimum = s.server.runMode == 'production' ? 12 : 6;
    if (!_usernamePattern.hasMatch(trimmedUsername)) {
      throw ArgumentError('Invalid username');
    }
    if (password.isNotEmpty &&
        (password.trim() != password || password.length < minimum)) {
      throw ArgumentError('Invalid credentials');
    }

    final targetEmail = '${trimmedUsername.toLowerCase()}$_labEmailDomain';
    await s.db.transaction((tx) async {
      await s.db.unsafeQuery(
        'SELECT pg_advisory_xact_lock(875203)',
        transaction: tx,
      );
      final auth = AuthServices.instance;
      final users = await Staff.db.find(
        s,
        where: (t) => t.lab.equals(true),
        orderBy: (t) => t.id,
        orderDescending: true,
        transaction: tx,
      );
      if (users.any((u) => u.doctor)) {
        throw StateError('Separate application accounts required');
      }

      EmailAccount? existingAccount;
      if (users.isNotEmpty) {
        final primary = users.first;
        existingAccount = await EmailAccount.db.findFirstRow(
          s,
          where: (t) =>
              t.authUserId.equals(UuidValue.fromString(primary.identity)),
          transaction: tx,
        );
        for (final extra in users.skip(1)) {
          await Staff.db.deleteRow(s, extra, transaction: tx);
          await auth.emailIdp.admin.deleteEmailAccountByAuthUserId(
            s,
            authUserId: UuidValue.fromString(extra.identity),
            transaction: tx,
          );
        }
        if (existingAccount == null) {
          await Staff.db.deleteRow(s, primary, transaction: tx);
        }
      }

      final collision = await EmailAccount.db.findFirstRow(
        s,
        where: (t) => t.email.equals(targetEmail),
        transaction: tx,
      );
      if (collision != null && collision.id != existingAccount?.id) {
        throw ArgumentError('Username is already in use');
      }

      if (existingAccount == null) {
        if (password.isEmpty) {
          throw ArgumentError(
            'Password is required to create laboratory login',
          );
        }
        final user = await auth.authUsers.create(s, transaction: tx);
        await auth.emailIdp.admin.createEmailAuthentication(
          s,
          authUserId: user.id,
          email: targetEmail,
          password: password,
          transaction: tx,
        );
        await Staff.db.insertRow(
          s,
          Staff(identity: user.id.toString(), doctor: false, lab: true),
          transaction: tx,
        );
        return;
      }

      final emailChanged = existingAccount.email != targetEmail;
      if (emailChanged) {
        await EmailAccount.db.updateRow(
          s,
          existingAccount.copyWith(email: targetEmail),
          transaction: tx,
        );
      }
      if (password.isNotEmpty) {
        await auth.emailIdp.admin.setPassword(
          s,
          email: targetEmail,
          password: password,
          transaction: tx,
        );
      }
      if (emailChanged || password.isNotEmpty) {
        await auth.tokenManager.revokeAllTokens(
          s,
          authUserId: existingAccount.authUserId,
          method: EmailIdp.method,
          transaction: tx,
        );
      }
    });
  }
}
