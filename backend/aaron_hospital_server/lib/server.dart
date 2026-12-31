import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

import 'src/access.dart';
import 'src/generated/endpoints.dart';
import 'src/generated/protocol.dart';
import 'src/web/routes/app_config_route.dart';
import 'src/web/routes/root.dart';

/// The starting point of the Serverpod server.
Future<Serverpod> run(List<String> args) async {
  // Initialize Serverpod and connect it with your generated code.
  final pod = Serverpod(args, Protocol(), Endpoints());

  // Initialize authentication services for the server.
  // Token managers will be used to validate and issue authentication keys,
  // and the identity providers will be the authentication options available for users.
  pod.initializeAuthServices(
    tokenManagerBuilders: [
      // Use JWT for authentication keys towards the server.
      JwtConfigFromPasswords(),
    ],
    identityProviderBuilders: [
      // Configure the email identity provider for email/password authentication.
      EmailIdpConfigFromPasswords(
        sendRegistrationVerificationCode: _sendRegistrationCode,
        sendPasswordResetVerificationCode: _sendPasswordResetCode,
        passwordValidationFunction: (password) {
          final minimum = pod.runMode == 'production' ? 12 : 6;
          return password.trim() == password && password.length >= minimum;
        },
      ),
    ],
  );

  configureClinicalNetwork(
    pod,
    AuthServices.instance.authenticationHandler,
  );

  // Setup a default page at the web root.
  // These are used by the default page.
  pod.webServer.addRoute(RootRoute(), '/');
  pod.webServer.addRoute(RootRoute(), '/index.html');

  // Serve all files in the web/static relative directory under /.
  // These are used by the default web page.
  final root = Directory(Uri(path: 'web/static').toFilePath());
  pod.webServer.addRoute(StaticRoute.directory(root));

  // Setup the app config route.
  // We build this configuration based on the servers api url and serve it to
  // the flutter app.
  pod.webServer.addRoute(
    AppConfigRoute(apiConfig: pod.config.apiServer),
    '/app/assets/assets/config.json',
  );

  // Checks if the flutter web app has been built and serves it if it has.
  final appDir = Directory(Uri(path: 'web/app').toFilePath());
  if (appDir.existsSync()) {
    // Serve the flutter web app under the /app path.
    pod.webServer.addRoute(
      FlutterRoute(
        Directory(
          Uri(path: 'web/app').toFilePath(),
        ),
      ),
      '/app',
    );
  } else {
    // If the flutter web app has not been built, serve the build app page.
    pod.webServer.addRoute(
      StaticRoute.file(
        File(
          Uri(path: 'web/pages/build_flutter_app.html').toFilePath(),
        ),
      ),
      '/app/**',
    );
  }

  // Start the server.
  await pod.start();
  final role = Platform.environment['AARON_PROVISION_ROLE'];
  if (role != null) {
    if (role != 'lab') {
      throw ArgumentError('Invalid staff role');
    }
    final password = Platform.environment['AARON_PROVISION_PASSWORD'];
    final minimum = pod.runMode == 'production' ? 12 : 6;
    if (password == null ||
        password.trim() != password ||
        password.length < minimum) {
      throw ArgumentError('Password does not meet the $pod.runMode policy');
    }
    final session = await pod.createSession();
    try {
      await session.db.transaction((tx) async {
        final auth = AuthServices.instance;
        await session.db.unsafeQuery(
          'SELECT pg_advisory_xact_lock(875203)',
          transaction: tx,
        );
        final current = await Staff.db.findFirstRow(
          session,
          where: (t) => t.lab.equals(true),
          transaction: tx,
        );
        if (current != null) {
          throw StateError('Application login already configured');
        }
        final username = Platform.environment['AARON_PROVISION_USERNAME']
            ?.trim()
            .toLowerCase();
        final user = await auth.authUsers.create(session, transaction: tx);
        await auth.emailIdp.admin.createEmailAuthentication(
          session,
          authUserId: user.id,
          email: username == null
              ? Platform.environment['AARON_PROVISION_EMAIL']!
              : '$username@$role.aaron.invalid',
          password: password,
          transaction: tx,
        );
        await Staff.db.insertRow(
          session,
          Staff(
            identity: user.id.toString(),
            doctor: false,
            lab: role == 'lab',
          ),
          transaction: tx,
        );
      });
      stdout.writeln(
        'Staff account provisioned. Restart without provisioning variables.',
      );
    } finally {
      await session.close();
      await pod.shutdown();
    }
  }
  return pod;
}

void _sendRegistrationCode(
  Session session, {
  required String email,
  required UuidValue accountRequestId,
  required String verificationCode,
  required Transaction? transaction,
}) {
  throw StateError('Staff provisioning required');
}

void _sendPasswordResetCode(
  Session session, {
  required String email,
  required UuidValue passwordResetRequestId,
  required String verificationCode,
  required Transaction? transaction,
}) {
  throw StateError('Password recovery is not configured');
}
