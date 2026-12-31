import 'package:flutter/foundation.dart' show kIsWeb;
// GetX 4 uses the Flutter SDK Material types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

import 'config.dart';
import 'branding.dart';
import 'server_url.dart';
import 'app.dart';
import 'features/registry/data/server_registry.dart';

Future<void> start() async {
  WidgetsFlutterBinding.ensureInitialized();
  late final String apiUrl;
  try {
    apiUrl = backendAddress();
  } catch (_) {
    runApp(
      MaterialApp(
        title: defaultWindowTitle,
        debugShowCheckedModeBanner: false,
        theme: theme,
        home: const Scaffold(
          body: Center(
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Text(
                  kIsWeb
                      ? '$defaultHospitalName\n\nOpen this site over HTTPS. If the problem persists, ask your administrator to check the API address.'
                      : '$defaultHospitalName\n\nSet the HTTPS address in server-url.txt beside this executable and restart.',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return;
  }
  runApp(HospitalApp(connect(apiUrl)));
}

ServerRegistry connect(String apiUrl) {
  final client = HospitalClient(apiUrl)
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authSessionManager = FlutterAuthSessionManager(
      storage: SecureClientAuthSuccessStorage(
        authSuccessStorageKey: 'medcore_clinical.session.$apiUrl',
      ),
    );
  return ServerRegistry(client);
}
