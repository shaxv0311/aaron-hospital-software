import 'package:flutter/foundation.dart';

import 'config.dart';

const _productionApi = 'https://187.127.177.197:8443/api/';

String backendAddress({String? explicit, bool release = !kDebugMode}) {
  final value = (explicit ?? configuredUrl).trim();
  if (value.isEmpty && explicit == null) {
    if (!release) return 'http://localhost:8080/';
    return kIsWeb && Uri.base.scheme == 'https'
        ? Uri.base.resolve('/api/').toString()
        : _productionApi;
  }
  final uri = Uri.tryParse(value);
  if (uri == null ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment ||
      (uri.scheme != 'https' && (release || !isLocalApi(uri)))) {
    throw const FormatException('Configure a valid HTTPS API address');
  }
  return value.endsWith('/') ? value : '$value/';
}

bool isLocalApi(Uri uri) =>
    uri.scheme == 'http' &&
    const {'localhost', '127.0.0.1', '::1'}.contains(uri.host);
