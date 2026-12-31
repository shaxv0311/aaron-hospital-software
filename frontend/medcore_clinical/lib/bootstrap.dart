import 'package:aaron_hospital_client/aaron_hospital_client.dart';
import 'package:flutter/widgets.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

import 'app.dart';
import 'features/registry/data/server_registry.dart';
import 'server_url.dart';

Future<void> start() async {
  WidgetsFlutterBinding.ensureInitialized();
  final client = Client(
    backendAddress(),
    connectionTimeout: const Duration(seconds: 12),
  )..connectivityMonitor = FlutterConnectivityMonitor();
  runApp(HospitalApp(ServerRegistry(client)));
}
