/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:serverpod/serverpod.dart' as _i1;

abstract class LabReport
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  LabReport._({
    this.id,
    required this.patientId,
    required this.test,
    required this.result,
    required this.remarks,
    required this.date,
    bool? released,
    int? revision,
    this.requestKey,
    this.invoice,
    this.history,
    this.referrer,
  }) : released = released ?? false,
       revision = revision ?? 0;

  factory LabReport({
    int? id,
    required int patientId,
    required String test,
    required String result,
    required String remarks,
    required DateTime date,
    bool? released,
    int? revision,
    String? requestKey,
    String? invoice,
    String? history,
    String? referrer,
  }) = _LabReportImpl;

  factory LabReport.fromJson(Map<String, dynamic> jsonSerialization) {
    return LabReport(
      id: jsonSerialization['id'] as int?,
      patientId: jsonSerialization['patientId'] as int,
      test: jsonSerialization['test'] as String,
      result: jsonSerialization['result'] as String,
      remarks: jsonSerialization['remarks'] as String,
      date: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['date']),
      released: jsonSerialization['released'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(jsonSerialization['released']),
      revision: jsonSerialization['revision'] as int?,
      requestKey: jsonSerialization['requestKey'] as String?,
      invoice: jsonSerialization['invoice'] as String?,
      history: jsonSerialization['history'] as String?,
      referrer: jsonSerialization['referrer'] as String?,
    );
  }

  static final t = LabReportTable();

  static const db = LabReportRepository._();

  @override
  int? id;

  int patientId;

  String test;

  String result;

  String remarks;

  DateTime date;

  bool released;

  int revision;

  String? requestKey;

  String? invoice;

  String? history;

  String? referrer;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [LabReport]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LabReport copyWith({
    int? id,
    int? patientId,
    String? test,
    String? result,
    String? remarks,
    DateTime? date,
    bool? released,
    int? revision,
    String? requestKey,
    String? invoice,
    String? history,
    String? referrer,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LabReport',
      if (id != null) 'id': id,
      'patientId': patientId,
      'test': test,
      'result': result,
      'remarks': remarks,
      'date': date.toJson(),
      'released': released,
      'revision': revision,
      if (requestKey != null) 'requestKey': requestKey,
      if (invoice != null) 'invoice': invoice,
      if (history != null) 'history': history,
      if (referrer != null) 'referrer': referrer,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LabReport',
      if (id != null) 'id': id,
      'patientId': patientId,
      'test': test,
      'result': result,
      'remarks': remarks,
      'date': date.toJson(),
      'released': released,
      'revision': revision,
      if (requestKey != null) 'requestKey': requestKey,
      if (invoice != null) 'invoice': invoice,
      if (history != null) 'history': history,
      if (referrer != null) 'referrer': referrer,
    };
  }

  static LabReportInclude include() {
    return LabReportInclude._();
  }

  static LabReportIncludeList includeList({
    _i1.WhereExpressionBuilder<LabReportTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<LabReportTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<LabReportTable>? orderByList,
    LabReportInclude? include,
  }) {
    return LabReportIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LabReport.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(LabReport.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LabReportImpl extends LabReport {
  _LabReportImpl({
    int? id,
    required int patientId,
    required String test,
    required String result,
    required String remarks,
    required DateTime date,
    bool? released,
    int? revision,
    String? requestKey,
    String? invoice,
    String? history,
    String? referrer,
  }) : super._(
         id: id,
         patientId: patientId,
         test: test,
         result: result,
         remarks: remarks,
         date: date,
         released: released,
         revision: revision,
         requestKey: requestKey,
         invoice: invoice,
         history: history,
         referrer: referrer,
       );

  /// Returns a shallow copy of this [LabReport]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LabReport copyWith({
    Object? id = _Undefined,
    int? patientId,
    String? test,
    String? result,
    String? remarks,
    DateTime? date,
    bool? released,
    int? revision,
    Object? requestKey = _Undefined,
    Object? invoice = _Undefined,
    Object? history = _Undefined,
    Object? referrer = _Undefined,
  }) {
    return LabReport(
      id: id is int? ? id : this.id,
      patientId: patientId ?? this.patientId,
      test: test ?? this.test,
      result: result ?? this.result,
      remarks: remarks ?? this.remarks,
      date: date ?? this.date,
      released: released ?? this.released,
      revision: revision ?? this.revision,
      requestKey: requestKey is String? ? requestKey : this.requestKey,
      invoice: invoice is String? ? invoice : this.invoice,
      history: history is String? ? history : this.history,
      referrer: referrer is String? ? referrer : this.referrer,
    );
  }
}

class LabReportUpdateTable extends _i1.UpdateTable<LabReportTable> {
  LabReportUpdateTable(super.table);

  _i1.ColumnValue<int, int> patientId(int value) => _i1.ColumnValue(
    table.patientId,
    value,
  );

  _i1.ColumnValue<String, String> test(String value) => _i1.ColumnValue(
    table.test,
    value,
  );

  _i1.ColumnValue<String, String> result(String value) => _i1.ColumnValue(
    table.result,
    value,
  );

  _i1.ColumnValue<String, String> remarks(String value) => _i1.ColumnValue(
    table.remarks,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> date(DateTime value) => _i1.ColumnValue(
    table.date,
    value,
  );

  _i1.ColumnValue<bool, bool> released(bool value) => _i1.ColumnValue(
    table.released,
    value,
  );

  _i1.ColumnValue<int, int> revision(int value) => _i1.ColumnValue(
    table.revision,
    value,
  );

  _i1.ColumnValue<String, String> requestKey(String? value) => _i1.ColumnValue(
    table.requestKey,
    value,
  );

  _i1.ColumnValue<String, String> invoice(String? value) => _i1.ColumnValue(
    table.invoice,
    value,
  );

  _i1.ColumnValue<String, String> history(String? value) => _i1.ColumnValue(
    table.history,
    value,
  );

  _i1.ColumnValue<String, String> referrer(String? value) => _i1.ColumnValue(
    table.referrer,
    value,
  );
}

class LabReportTable extends _i1.Table<int?> {
  LabReportTable({super.tableRelation}) : super(tableName: 'lab_report') {
    updateTable = LabReportUpdateTable(this);
    patientId = _i1.ColumnInt(
      'patientId',
      this,
    );
    test = _i1.ColumnString(
      'test',
      this,
    );
    result = _i1.ColumnString(
      'result',
      this,
    );
    remarks = _i1.ColumnString(
      'remarks',
      this,
    );
    date = _i1.ColumnDateTime(
      'date',
      this,
    );
    released = _i1.ColumnBool(
      'released',
      this,
      hasDefault: true,
    );
    revision = _i1.ColumnInt(
      'revision',
      this,
      hasDefault: true,
    );
    requestKey = _i1.ColumnString(
      'requestKey',
      this,
    );
    invoice = _i1.ColumnString(
      'invoice',
      this,
    );
    history = _i1.ColumnString(
      'history',
      this,
    );
    referrer = _i1.ColumnString(
      'referrer',
      this,
    );
  }

  late final LabReportUpdateTable updateTable;

  late final _i1.ColumnInt patientId;

  late final _i1.ColumnString test;

  late final _i1.ColumnString result;

  late final _i1.ColumnString remarks;

  late final _i1.ColumnDateTime date;

  late final _i1.ColumnBool released;

  late final _i1.ColumnInt revision;

  late final _i1.ColumnString requestKey;

  late final _i1.ColumnString invoice;

  late final _i1.ColumnString history;

  late final _i1.ColumnString referrer;

  @override
  List<_i1.Column> get columns => [
    id,
    patientId,
    test,
    result,
    remarks,
    date,
    released,
    revision,
    requestKey,
    invoice,
    history,
    referrer,
  ];
}

class LabReportInclude extends _i1.IncludeObject {
  LabReportInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => LabReport.t;
}

class LabReportIncludeList extends _i1.IncludeList {
  LabReportIncludeList._({
    _i1.WhereExpressionBuilder<LabReportTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(LabReport.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => LabReport.t;
}

class LabReportRepository {
  const LabReportRepository._();

  /// Returns a list of [LabReport]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<LabReport>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<LabReportTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<LabReportTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<LabReportTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<LabReport>(
      where: where?.call(LabReport.t),
      orderBy: orderBy?.call(LabReport.t),
      orderByList: orderByList?.call(LabReport.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [LabReport] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<LabReport?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<LabReportTable>? where,
    int? offset,
    _i1.OrderByBuilder<LabReportTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<LabReportTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<LabReport>(
      where: where?.call(LabReport.t),
      orderBy: orderBy?.call(LabReport.t),
      orderByList: orderByList?.call(LabReport.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [LabReport] by its [id] or null if no such row exists.
  Future<LabReport?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<LabReport>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [LabReport]s in the list and returns the inserted rows.
  ///
  /// The returned [LabReport]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<LabReport>> insert(
    _i1.DatabaseSession session,
    List<LabReport> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<LabReport>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [LabReport] and returns the inserted row.
  ///
  /// The returned [LabReport] will have its `id` field set.
  Future<LabReport> insertRow(
    _i1.DatabaseSession session,
    LabReport row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<LabReport>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [LabReport]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<LabReport>> update(
    _i1.DatabaseSession session,
    List<LabReport> rows, {
    _i1.ColumnSelections<LabReportTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<LabReport>(
      rows,
      columns: columns?.call(LabReport.t),
      transaction: transaction,
    );
  }

  /// Updates a single [LabReport]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<LabReport> updateRow(
    _i1.DatabaseSession session,
    LabReport row, {
    _i1.ColumnSelections<LabReportTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<LabReport>(
      row,
      columns: columns?.call(LabReport.t),
      transaction: transaction,
    );
  }

  /// Updates a single [LabReport] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<LabReport?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<LabReportUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<LabReport>(
      id,
      columnValues: columnValues(LabReport.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [LabReport]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<LabReport>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<LabReportUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<LabReportTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<LabReportTable>? orderBy,
    _i1.OrderByListBuilder<LabReportTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<LabReport>(
      columnValues: columnValues(LabReport.t.updateTable),
      where: where(LabReport.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LabReport.t),
      orderByList: orderByList?.call(LabReport.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [LabReport]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<LabReport>> delete(
    _i1.DatabaseSession session,
    List<LabReport> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<LabReport>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [LabReport].
  Future<LabReport> deleteRow(
    _i1.DatabaseSession session,
    LabReport row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<LabReport>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<LabReport>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<LabReportTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<LabReport>(
      where: where(LabReport.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<LabReportTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<LabReport>(
      where: where?.call(LabReport.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [LabReport] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<LabReportTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<LabReport>(
      where: where(LabReport.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
