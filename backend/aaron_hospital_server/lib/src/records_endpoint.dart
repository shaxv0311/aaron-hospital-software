import 'package:image/image.dart' as img;
import 'dart:convert';
import 'package:serverpod/serverpod.dart';
import 'generated/protocol.dart';
import 'access.dart';
import 'reference_range.dart';

const sections = [
  'Diagnosis',
  'Presenting Complaints',
  'On Examination',
  'Treatment Given',
  'Course of the Hospital',
  'Discharge Advice',
  'Diet Advice',
  'Instruction',
  'Others',
];

class RecordsEndpoint extends HospitalEndpoint {
  Future<void> _check(Session s, String kind) async {
    if (![
      'settings',
      'doctors',
      'templates',
      'discharges',
      'catalog',
    ].contains(kind)) {
      throw ArgumentError('Unknown kind');
    }
    await authorize(
      s,
      doctor: ['doctors', 'templates', 'discharges'].contains(kind),
      lab: kind == 'catalog',
    );
  }

  Future<List<HospitalEntry>> list(Session s, String kind) async {
    await _check(s, kind);
    return HospitalEntry.db.find(
      s,
      where: (t) => t.kind.equals(kind),
      orderBy: (t) => t.id,
      orderDescending: true,
    );
  }

  Future<void> remove(Session s, String kind, int id, int revision) async {
    await _check(s, kind);
    if (!['catalog', 'templates', 'doctors'].contains(kind)) {
      throw StateError('Protected record');
    }
    final removed = await HospitalEntry.db.deleteWhere(
      s,
      where: (t) =>
          t.kind.equals(kind) & t.id.equals(id) & t.revision.equals(revision),
    );
    if (removed.isEmpty) throw StateError('Record changed');
  }

  Future<HospitalEntry> save(Session s, HospitalEntry entry) async {
    await _check(s, entry.kind);
    if (entry.title.trim().isEmpty || entry.total < 0) {
      throw ArgumentError('Invalid record');
    }
    entry.paid = 0;
    if (entry.kind != 'discharges') {
      entry.patientId = null;
      entry.doctorIds = null;
      entry.locked = false;
    }
    if (entry.kind == 'settings') {
      entry.title = entry.title.trim();
      final data = entry.content.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(entry.content) as Map;
      for (final key in ['address', 'contact', 'header', 'footer']) {
        if (data[key] != null &&
            (data[key] is! String || data[key].length > 500)) {
          throw ArgumentError('Invalid branding');
        }
      }
      final logo = data['logo'];
      if (logo != null && logo != '') {
        if (logo is! String || logo.length > 349528) {
          throw ArgumentError('Invalid logo');
        }
        final bytes = base64Decode(logo);
        final img.Decoder decoder = img.PngDecoder().isValidFile(bytes)
            ? img.PngDecoder()
            : img.JpegDecoder();
        final info = decoder.startDecode(bytes);
        if (bytes.length > 262144 ||
            info == null ||
            info.width > 1024 ||
            info.height > 1024 ||
            decoder.decodeFrame(0) == null) {
          throw ArgumentError('Invalid logo');
        }
      }
    }
    if (entry.kind == 'doctors') {
      entry.title = entry.title.trim();
      if ((entry.qualification ?? '').trim().isEmpty ||
          ((entry.mobile ?? '').isNotEmpty &&
              !RegExp(r'^\+?[0-9]{7,15}$').hasMatch(entry.mobile!))) {
        throw ArgumentError('Invalid doctor details');
      }
      entry.content = '';
    }
    if (entry.kind == 'catalog') {
      final keys = <String>{};
      for (final test in jsonDecode(entry.content) as List) {
        if (!keys.add(test['key']) ||
            (test['name'] as String).trim().isEmpty ||
            test['unit'] is! String ||
            !validRange(test['range']) ||
            test['active'] is! bool) {
          throw ArgumentError('Invalid test');
        }
      }
    }
    if (entry.kind == 'templates') {
      final body = jsonDecode(entry.content);
      if (!sections.contains(body['section']) ||
          (body['text'] as String).trim().isEmpty) {
        throw ArgumentError('Invalid template');
      }
    }
    return s.db.transaction((tx) async {
      await s.db.unsafeQuery(
        'SELECT pg_advisory_xact_lock(875202)',
        transaction: tx,
      );
      if (entry.kind == 'settings' &&
          entry.id == null &&
          await HospitalEntry.db.findFirstRow(
                s,
                where: (t) => t.kind.equals('settings'),
                transaction: tx,
              ) !=
              null) {
        throw StateError('Refresh settings');
      }
      if (entry.kind == 'discharges') {
        final data = jsonDecode(entry.content) as Map;
        final patient = await Patient.db.findById(
          s,
          entry.patientId!,
          transaction: tx,
        );
        if (patient == null || (patient.archived && entry.id == null)) {
          throw StateError('Patient required');
        }
        data['patientDetails'] =
            'Mobile ${patient.mobile}    Address ${patient.address}';
        final ids = entry.doctorIds ?? [?entry.doctorId];
        if (ids.toSet().length != ids.length || (entry.locked && ids.isEmpty)) {
          throw ArgumentError('Select distinct doctors before finalizing');
        }
        final doctors = <int, HospitalEntry>{};
        if (ids.isNotEmpty) {
          final rows = await HospitalEntry.db.find(
            s,
            where: (t) => t.kind.equals('doctors') & t.id.inSet(ids.toSet()),
            transaction: tx,
          );
          for (final d in rows) {
            doctors[d.id!] = d;
          }
        }
        final snapshots = <Map<String, dynamic>>[];
        for (final id in ids) {
          final d = doctors[id];
          if (d == null) {
            throw StateError('Select an available doctor');
          }
          final revision =
              data['doctorRevisions']?['$id'] ??
              (id == entry.doctorId ? data['doctorRevision'] : null);
          if (revision != d.revision) {
            throw StateError('Doctor changed. Reload the form.');
          }
          snapshots.add({
            'id': id,
            'name': d.title,
            'qualification': d.qualification,
            'registrationNumber': d.registrationNumber,
            'specialization': d.specialization,
            'mobile': d.mobile,
            'address': d.address,
            'revision': d.revision,
          });
        }
        entry.doctorIds = ids;
        entry.doctorId = ids.firstOrNull;
        data['consultants'] = snapshots;
        data.remove('signature');
        if (snapshots.isNotEmpty) {
          final signer = snapshots.first;
          final name = (signer['name'] as String).trim().replaceFirst(
            RegExp(r'^(?:dr(?:\.\s*|\s+))+', caseSensitive: false),
            '',
          );
          data['signature'] =
              "Dr. $name\n${signer['qualification']}\n${signer['registrationNumber'] ?? ''}";
        }
        if (entry.summaryLocal != null) DateTime.parse(entry.summaryLocal!);
        data['summaryLocal'] = entry.summaryLocal;
        data['ipNumber'] = entry.ipNumber;
        final from = DateTime.parse(data['from']).toUtc(),
            to = DateTime.parse(data['to']).toUtc();
        if (to.isBefore(from)) throw ArgumentError('Invalid dates');
        final selected = (data['selected'] as List).cast<String>().toSet();
        final reports = await LabReport.db.find(
          s,
          where: (t) =>
              t.patientId.equals(entry.patientId!) & t.released.equals(true),
          orderBy: (t) => t.date,
          transaction: tx,
        );
        final rows = <Map>[];
        for (final r in reports) {
          if (!r.result.startsWith('[')) continue;
          for (final line in jsonDecode(r.result)) {
            if (selected.remove('${r.id}:${r.revision}:${line["key"]}')) {
              rows.add({
                ...line as Map,
                'report': r.id,
                'date': r.date.toIso8601String(),
              });
            }
          }
        }
        if (selected.isNotEmpty) throw StateError('Investigation changed');
        data['investigations'] = rows;
        data['identity'] =
            '${patient.name}   OP.No ${patient.serial.toString().padLeft(2, "0")}/${patient.year}   ${patient.age} ${patient.unit} / ${patient.sex}';
        final values = data['values'] as Map;
        final rendered = <String, String>{};
        for (final section in sections) {
          final text = (data['texts'][section] ?? '') as String;
          rendered[section] = text.replaceAllMapped(
            RegExp(r'\{\{([^{}]+)\}\}'),
            (m) {
              final value = (values['$section:${m[1]}'] ?? '')
                  .toString()
                  .trim();
              if (value.isEmpty && entry.locked) {
                throw ArgumentError('Missing template field');
              }
              return value;
            },
          );
        }
        if (entry.locked &&
            (rendered['Diagnosis']!.trim().isEmpty ||
                rendered.values.any(
                  (v) => v.contains('{{') || v.contains('}}'),
                ))) {
          throw ArgumentError('Incomplete summary');
        }
        data['rendered'] = rendered;
        entry.title = rendered['Diagnosis']!.isEmpty
            ? 'Draft'
            : rendered['Diagnosis']!;
        entry.content = jsonEncode(data);
      }
      if (entry.id == null) {
        entry.revision = 0;
        return HospitalEntry.db.insertRow(s, entry, transaction: tx);
      }
      final old = await HospitalEntry.db.findById(
        s,
        entry.id!,
        transaction: tx,
      );
      if (old == null ||
          old.kind != entry.kind ||
          old.revision != entry.revision ||
          old.locked ||
          entry.patientId != old.patientId) {
        throw StateError('Record changed');
      }
      entry.revision++;
      return HospitalEntry.db.updateRow(s, entry, transaction: tx);
    });
  }
}
