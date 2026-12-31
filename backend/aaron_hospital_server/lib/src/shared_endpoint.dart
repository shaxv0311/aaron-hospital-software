import 'package:serverpod/serverpod.dart';
import 'generated/protocol.dart';
import 'access.dart';

class SharedEndpoint extends HospitalEndpoint {
  /// Validate the application assignment without returning clinical records.
  Future<bool> hasAccess(Session s, bool laboratory) async {
    final identity = s.authenticated?.userIdentifier;
    if (identity == null) return false;
    final staff = await Staff.db.findFirstRow(
      s,
      where: (t) => t.identity.equals(identity),
    );
    return staff != null && (laboratory ? staff.lab : staff.doctor);
  }

  /// A page of patients or reports. Detail requests use the same access checks.
  Future<DirectoryResult> directory(
    Session s,
    bool laboratory,
    String kind,
    String search,
    int offset,
    int? patientId,
    int? reportId,
    DateTime? start,
    DateTime? end,
  ) async {
    await authorize(s, doctor: !laboratory, lab: laboratory);
    if (offset < 0 ||
        !['patients', 'reports', 'bills'].contains(kind) ||
        (kind == 'bills' && !laboratory)) {
      throw ArgumentError('Invalid directory');
    }
    final people = kind == 'patients';
    final params = <String, Object?>{'skip': offset};
    final clauses = <String>[if (people && patientId == null) 'not p.archived'];
    if (patientId != null) {
      clauses.add('p.id = @patient');
      params['patient'] = patientId;
    }
    if (!people) {
      if (!laboratory) clauses.add('r.released');
      if (kind == 'bills') clauses.add('r.invoice is not null');
      if (reportId != null) {
        clauses.add('r.id = @report');
        params['report'] = reportId;
      }
      if (start != null) {
        clauses.add('r.date >= @start');
        params['start'] = start.toUtc();
      }
      if (end != null) {
        clauses.add('r.date < @end');
        params['end'] = end.toUtc();
      }
    }
    if (search.trim().isNotEmpty) {
      final fields = [
        "case when p.serial < 10 then '0' else '' end || p.serial || '/' || p.year",
        'p.name',
        'p.mobile',
        if (!people) ...['r.test', "'LAB-' || r.id", "'BILL-' || r.id"],
      ];
      clauses.add(
        "strpos(lower(concat_ws(' ', ${fields.join(', ')})), lower(@term)) > 0",
      );
      params['term'] = search.trim();
    }
    final where = clauses.isEmpty ? '' : "where ${clauses.join(' and ')}";
    final source = people
        ? 'hospital_patient p'
        : 'lab_report r join hospital_patient p on p.id = r."patientId"';
    final order = people ? 'p.id desc' : 'r.date desc, r.id desc';
    // Only constant SQL fragments are interpolated. User values are bound.
    final page = await s.db.unsafeQuery(
      '''select p.id, ${people ? 'null' : 'r.id'}, count(*) over ()
         from $source $where order by $order limit 50 offset @skip''',
      parameters: QueryParameters.named(params),
    );
    if (page.isEmpty) {
      return DirectoryResult(patients: [], reports: [], latest: {}, total: 0);
    }
    final ids = page.map((row) => row[0] as int).toSet();
    final reportIds = page.map((row) => row[1]).whereType<int>().toSet();
    final patients = await Patient.db.find(
      s,
      where: (t) => t.id.inSet(ids),
      orderBy: (t) => t.id,
      orderDescending: true,
    );
    final latest = <String, DateTime>{};
    if (people && laboratory) {
      final dates = await s.db.unsafeQuery(
        '''select "patientId", max(date) from lab_report
           where "patientId" = any(@ids::bigint[]) group by "patientId"''',
        parameters: QueryParameters.named({'ids': ids.toList()}),
      );
      for (final row in dates) {
        latest[row[0].toString()] = row[1] as DateTime;
      }
    }
    final reports = <LabReport>[];
    if (reportIds.isNotEmpty) {
      final records = await LabReport.db.find(
        s,
        where: (t) => laboratory
            ? t.id.inSet(reportIds)
            : t.id.inSet(reportIds) & t.released.equals(true),
      );
      final byId = {for (final r in records) r.id: r};
      for (final id in reportIds) {
        final r = byId[id];
        if (r != null) {
          reports.add(
            laboratory ? r : r.copyWith(invoice: null, requestKey: null),
          );
        }
      }
    }
    return DirectoryResult(
      patients: patients,
      reports: reports,
      latest: latest,
      total: page.first[2] as int,
    );
  }

  Future<List<Patient>> patients(Session s) async {
    await authorize(s);
    return Patient.db.find(
      s,
      where: (t) => t.archived.equals(false),
      orderBy: (t) => t.id,
      orderDescending: true,
    );
  }

  Future<void> deletePatient(Session s, int id, int revision) async {
    await authorize(s);
    await s.db.transaction((tx) async {
      for (final lock in [875201, 875202]) {
        await s.db.unsafeQuery(
          'SELECT pg_advisory_xact_lock($lock)',
          transaction: tx,
        );
      }
      final patient = await Patient.db.findById(s, id, transaction: tx);
      if (patient == null || patient.archived || patient.revision != revision) {
        throw StateError('Patient changed');
      }
      final linked =
          await LabReport.db.findFirstRow(
                s,
                where: (t) => t.patientId.equals(id),
                transaction: tx,
              ) !=
              null ||
          await HospitalEntry.db.findFirstRow(
                s,
                where: (t) => t.patientId.equals(id),
                transaction: tx,
              ) !=
              null;
      if (linked) {
        patient.archived = true;
        patient.revision++;
        await Patient.db.updateRow(s, patient, transaction: tx);
      } else {
        await Patient.db.deleteRow(s, patient, transaction: tx);
      }
    });
  }

  Future<int> nextNumber(Session s, int year) async {
    await authorize(s);
    final last = await Patient.db.findFirstRow(
      s,
      where: (t) => t.year.equals(year),
      orderBy: (t) => t.serial,
      orderDescending: true,
    );
    return (last?.serial ?? 0) + 1;
  }

  Future<Patient> savePatient(Session s, Patient input) async {
    await authorize(s);
    if (input.name.trim().isEmpty ||
        input.age < 0 ||
        input.archived ||
        !['Years', 'Days', 'Months'].contains(input.unit) ||
        !['Male', 'Female', 'Other'].contains(input.sex)) {
      throw ArgumentError('Invalid patient');
    }
    if (input.year == 0) input.year = DateTime.now().year;
    if (input.year < 1000 || input.year > 9999 || input.serial < 0) {
      throw ArgumentError('Invalid OP.No');
    }
    return s.db.transaction((tx) async {
      await s.db.unsafeQuery(
        'SELECT pg_advisory_xact_lock(875201)',
        transaction: tx,
      );
      final last = await Patient.db.findFirstRow(
        s,
        where: (t) => t.year.equals(input.year),
        orderBy: (t) => t.serial,
        orderDescending: true,
        transaction: tx,
      );
      if (input.serial == 0) input.serial = (last?.serial ?? 0) + 1;
      final duplicate = await Patient.db.findFirstRow(
        s,
        where: (t) => t.year.equals(input.year) & t.serial.equals(input.serial),
        transaction: tx,
      );
      if (duplicate != null && duplicate.id != input.id) {
        throw StateError('OP.No already registered');
      }
      if (input.id == null) {
        input.revision = 0;
        return Patient.db.insertRow(s, input, transaction: tx);
      }
      final old = await Patient.db.findById(s, input.id!, transaction: tx);
      if (old == null || old.archived || old.revision != input.revision) {
        throw StateError('Patient changed');
      }
      input.revision++;
      return Patient.db.updateRow(s, input, transaction: tx);
    });
  }
}
