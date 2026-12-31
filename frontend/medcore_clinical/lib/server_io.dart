import 'dart:io';

String deploymentUrl() {
  if (!Platform.isWindows) return '';
  final file = File.fromUri(
    File(Platform.resolvedExecutable).uri.resolve('server-url.txt'),
  );
  return file.existsSync() ? file.readAsStringSync() : '';
}
