import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

import 'branding.dart';

HospitalBrand? cachedBrand() => null;

int _generation = 0;

Future<void> updateIcon(HospitalBrand brand) async {
  if (!Platform.isWindows) return;
  final generation = ++_generation;
  final bytes = brand.logo ?? await bundledLogo();
  if (generation != _generation) return;
  try {
    final image = bytes == null ? null : img.decodeImage(bytes, frame: 0);
    Uint8List? png;
    if (image != null) {
      final icon = img.Image(width: 64, height: 64, numChannels: 4);
      final scaled = img.copyResize(
        image,
        width: image.width >= image.height ? 64 : null,
        height: image.height > image.width ? 64 : null,
        interpolation: img.Interpolation.average,
      );
      img.compositeImage(icon, scaled, center: true);
      png = img.encodePng(icon);
    }
    await const MethodChannel('hospital/branding')
        .invokeMethod<void>('icon', png);
  } on MissingPluginException {
    // Widget tests have no Windows runner.
  } on PlatformException {
    // Keep the previous icon if Windows cannot load this image.
  }
}
