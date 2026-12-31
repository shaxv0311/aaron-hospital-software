import 'dart:convert';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

const defaultHospitalName = 'Aaron Hospital';
const moduleName = 'Laboratory Management';
const defaultWindowTitle = '$defaultHospitalName — $moduleName';
const defaultLogo = 'assets/images/aaron_hospital_logo.png';

String hospitalTitle(Object? value) =>
    value is String && value.trim().isNotEmpty
    ? value.trim()
    : defaultHospitalName;

Uint8List? logoBytes(Object? value) {
  if (value is! String || value.isEmpty || value.length > 349528) return null;
  try {
    final bytes = base64Decode(value);
    if (bytes.length > 262144) return null;
    final img.Decoder decoder = img.PngDecoder().isValidFile(bytes)
        ? img.PngDecoder()
        : img.JpegDecoder();
    final info = decoder.startDecode(bytes);
    if (info == null ||
        info.width > 1024 ||
        info.height > 1024 ||
        decoder.decodeFrame(0) == null) {
      return null;
    }
    return bytes;
  } catch (_) {
    return null;
  }
}

Future<Uint8List?> bundledLogo() async {
  try {
    return (await rootBundle.load(defaultLogo)).buffer.asUint8List();
  } catch (_) {
    return null;
  }
}

class HospitalBrand {
  final String name;
  String get windowTitle => '$name — $moduleName';
  final Uint8List? logo;
  const HospitalBrand([this.name = defaultHospitalName, this.logo]);
  factory HospitalBrand.from(Map data) =>
      HospitalBrand(hospitalTitle(data['name']), logoBytes(data['logo']));
}

class HospitalLogo extends StatelessWidget {
  const HospitalLogo(this.bytes, {this.size = 40, super.key});
  final Uint8List? bytes;
  final double size;
  @override
  Widget build(BuildContext context) {
    Widget fallback() => Image.asset(
      defaultLogo,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
    return bytes == null
        ? fallback()
        : Image.memory(
            bytes!,
            width: size,
            height: size,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => fallback(),
          );
  }
}
