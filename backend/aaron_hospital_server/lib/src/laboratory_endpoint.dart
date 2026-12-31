import 'dart:convert';
import 'package:serverpod/serverpod.dart';
import 'generated/protocol.dart';
import 'access.dart';
import 'reference_range.dart';

class LaboratoryEndpoint extends HospitalEndpoint {
  Future<void> moveTest(
    Session s,
    HospitalEntry source,
    HospitalEntry target,
    String content,
  ) async {
    await authorize(s, lab: true);
    final test = jsonDecode(content) as Map;
    if (source.id == target.id ||
        (test['name'] as String).trim().isEmpty ||
        test['active'] is! bool ||
        test['unit'] is! String ||
        !validRange(test['range'])) {
      throw ArgumentError('Invalid test');
    }
    await s.db.transaction((tx) async {
      await s.db.unsafeQuery(
        'SELECT pg_advisory_xact_lock(875202)',
        transaction: tx,
      );
      for (final input in [source, target]) {
        final row = await HospitalEntry.db.findById(
          s,
          input.id!,
          transaction: tx,
        );
        if (row == null ||
            row.kind != 'catalog' ||
            row.revision != input.revision) {
          throw StateError('Catalog changed');
        }
        final items = jsonDecode(row.content) as List;
        final index = items.indexWhere((v) => v['key'] == test['key']);
        if (input.id == source.id) {
          if (index < 0) throw StateError('Missing test');
          items.removeAt(index);
        } else {
          if (index >= 0) throw StateError('Duplicate test');
          items.add(test);
        }
        row.content = jsonEncode(items);
        row.revision++;
        await HospitalEntry.db.updateRow(s, row, transaction: tx);
      }
    });
  }

  Future<List<LabReport>> reports(Session s) async {
    await authorize(s, lab: true);
    return LabReport.db.find(s, orderBy: (t) => t.date, orderDescending: true);
  }

  Future<LabReport> saveReport(Session s, LabReport report) async {
    await authorize(s, lab: true);
    final key = report.requestKey;
    if (key == null || key.trim().isEmpty) {
      throw ArgumentError('Missing request key');
    }
    return s.db.transaction((tx) async {
      await s.db.unsafeQuery(
        'SELECT pg_advisory_xact_lock(875202)',
        transaction: tx,
      );
      final existing = await LabReport.db.findFirstRow(
        s,
        where: (t) => t.requestKey.equals(key),
        transaction: tx,
      );
      if (existing != null &&
          report.id == null &&
          existing.patientId == report.patientId) {
        return existing;
      }
      if (existing?.id != report.id ||
          existing != null &&
              (existing.patientId != report.patientId ||
                  existing.revision != report.revision ||
                  existing.released && !report.released)) {
        throw StateError('Report changed');
      }
      final patient = await Patient.db.findById(
        s,
        report.patientId,
        transaction: tx,
      );
      if (patient == null || (patient.archived && existing == null)) {
        throw ArgumentError('Patient required');
      }
      final available = <String, Map>{};
      if (existing == null) {
        final categories = await HospitalEntry.db.find(
          s,
          where: (t) => t.kind.equals('catalog'),
          transaction: tx,
        );
        for (final cat in categories) {
          if (!cat.content.startsWith('[')) continue;
          for (final test in jsonDecode(cat.content)) {
            if (test['active'] == true) {
              available[test['key']] = {
                ...test as Map,
                'category': cat.title,
                'categoryId': cat.id,
                'price': cat.total,
              };
            }
          }
        }
      } else {
        for (final line in jsonDecode(existing.result)) {
          available[line['key']] = line;
        }
      }
      final lines = <Map>[];
      final amounts = <int, Map>{};
      for (final input in jsonDecode(report.result) as List) {
        final value = (input['value'] as String).trim();
        if (value.isEmpty) continue;
        final test = available.remove(input['key']);
        if (test == null) throw ArgumentError('Unknown or duplicate test');
        if (input.containsKey('range') && !validRange(input['range'])) {
          throw ArgumentError('Invalid reference range');
        }
        if (input.containsKey('unit') && input['unit'] is! String) {
          throw ArgumentError('Invalid unit');
        }
        lines.add({
          ...test,
          'value': value,
          if (input.containsKey('unit')) 'unit': input['unit'],
          if (input.containsKey('range')) 'range': input['range'],
        });
        amounts[test['categoryId']] = {
          'name': test['category'],
          'price': test['price'],
        };
      }
      if (lines.isEmpty || existing != null && available.isNotEmpty) {
        throw ArgumentError('Enter all requested values');
      }
      report.result = jsonEncode(lines);
      report.test = lines.map((v) => v['name']).join(', ');
      report.date = existing?.date ?? report.date.toUtc();
      report.invoice =
          existing?.invoice ??
          jsonEncode({
            'patient': patient.name,
            'op':
                '${patient.serial.toString().padLeft(2, "0")}/${patient.year}',
            'lines': amounts.values.toList(),
            'total': amounts.values.fold<int>(
              0,
              (a, b) => a + (b['price'] as int),
            ),
          });
      final history = jsonDecode(existing?.history ?? '[]') as List;
      if (existing != null && existing.released) {
        if (existing.result == report.result &&
            existing.remarks == report.remarks &&
            existing.referrer == report.referrer) {
          throw StateError('Unchanged release');
        }
        history.add({
          'revision': existing.revision,
          'result': existing.result,
          'remarks': existing.remarks,
          'referrer': existing.referrer,
          'replaced': DateTime.now().toUtc().toIso8601String(),
        });
      }
      report.history = jsonEncode(history);
      report.revision = (existing?.revision ?? -1) + 1;
      if (existing == null) {
        return LabReport.db.insertRow(s, report, transaction: tx);
      }
      return LabReport.db.updateRow(s, report, transaction: tx);
    });
  }
}
