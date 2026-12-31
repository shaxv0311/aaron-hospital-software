import 'dart:convert';

import 'package:web/web.dart' as web;

import 'branding.dart';
import 'server_url.dart';

// Cache only the two public display fields, scoped to this deployment.
String get _cacheKey => 'hospital.brand.v1.${backendAddress()}';

HospitalBrand? cachedBrand() {
  try {
    final saved = web.window.localStorage.getItem(_cacheKey);
    if (saved != null && saved.length < 400000) {
      return HospitalBrand.from(jsonDecode(saved) as Map);
    }
  } catch (_) {
    // Storage can be disabled by browser policy.
  }
  return null;
}

void updateIcon(HospitalBrand brand) {
  try {
    web.window.localStorage.setItem(
      _cacheKey,
      jsonEncode({
        'name': brand.name,
        if (brand.logo != null) 'logo': base64Encode(brand.logo!),
      }),
    );
  } catch (_) {
    // Branding remains available in memory.
  }

  final link =
      web.document.querySelector('link[rel="icon"]') as web.HTMLLinkElement?;
  final bytes = brand.logo;
  final type = bytes != null && bytes.first == 255 ? 'image/jpeg' : 'image/png';
  link?.type = type;
  link?.href = bytes == null
      ? 'assets/assets/images/aaron_hospital_logo.png'
      : 'data:$type;base64,${base64Encode(bytes)}';
}
