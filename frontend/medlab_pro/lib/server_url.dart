import 'package:flutter/foundation.dart';

import 'config.dart';
import 'server_web.dart' if (dart.library.io) 'server_io.dart';

String backendAddress({String? explicit, bool release = kReleaseMode}) {
  final value =
      (explicit ?? (configuredUrl.isEmpty ? deploymentUrl() : configuredUrl))
          .trim();
  if (!release && value.isEmpty) return 'http://localhost:8080/';
  final uri = Uri.tryParse(value);
  if (uri == null ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment ||
      !(uri.scheme == 'https' || !release && uri.scheme == 'http')) {
    throw const FormatException('Configure a valid HTTPS API address');
  }
  return value.endsWith('/') ? value : '$value/';
}
