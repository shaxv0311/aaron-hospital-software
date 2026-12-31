import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import 'generated/protocol.dart';

/// Only the two public fields used before authentication.
class BrandingEndpoint extends Endpoint {
  Future<Map<String, String>> current(Session session) async {
    final entry = await HospitalEntry.db.findFirstRow(
      session,
      where: (t) => t.kind.equals('settings'),
      orderBy: (t) => t.id,
      orderDescending: true,
    );
    if (entry == null) return {};
    final data = entry.content.isEmpty ? {} : jsonDecode(entry.content) as Map;
    return {
      'name': entry.title,
      if (data['logo'] is String) 'logo': data['logo'],
    };
  }
}
