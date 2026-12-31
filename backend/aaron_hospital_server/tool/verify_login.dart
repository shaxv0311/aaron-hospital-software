import 'dart:io';
import 'package:aaron_hospital_server/server.dart' as app;

Future<void> main() async {
  if (Platform.environment['AARON_ISOLATED_TEST'] != '1') {
    throw StateError('Requires disposable test database');
  }
  final pod = await app.run(['--mode', 'test']);
  try {
    final result = await Process.run(Platform.resolvedExecutable, [
      'run',
      'tool/verify_login.dart',
      '${pod.server.port}',
    ], workingDirectory: '../aaron_hospital_client');
    stdout.write(result.stdout);
    stderr.write(result.stderr);
    exitCode = result.exitCode;
  } finally {
    await pod.shutdown();
  }
}
