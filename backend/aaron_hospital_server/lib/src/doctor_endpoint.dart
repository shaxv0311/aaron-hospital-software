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

  /// The password and its hash never leave the identity provider.
  Future<Map<String, String>> labLoginStatus(Session s) async {
    await authorize(s, doctor: true);
    final staff = await Staff.db.findFirstRow(
      s,
      where: (t) => t.lab.equals(true),
      orderBy: (t) => t.id,
      orderDescending: true,
    );
    if (staff == null) return {'username': ''};
    final account = await EmailAccount.db.findFirstRow(
      s,
      where: (t) => t.authUserId.equals(UuidValue.fromString(staff.identity)),
    );
    final email = account?.email ?? '';
    return {
      'username': email.endsWith(_labEmailDomain)
          ? email.substring(0, email.length - _labEmailDomain.length)
          : email,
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
        // Retain legacy records. Only the most recent lab identity is active.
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
