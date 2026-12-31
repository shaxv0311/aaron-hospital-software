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
import 'package:aaron_hospital_server/src/generated/protocol.dart' as _i2;

abstract class HospitalEntry
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  HospitalEntry._({
    this.id,
    required this.kind,
    required this.title,
    required this.content,
    this.patientId,
    int? total,
    int? paid,
    bool? locked,
    int? revision,
    this.qualification,
    this.specialization,
    this.registrationNumber,
    this.mobile,
    this.address,
    this.doctorId,
    this.ipNumber,
    this.summaryLocal,
    this.doctorIds,
  }) : total = total ?? 0,
       paid = paid ?? 0,
       locked = locked ?? false,
       revision = revision ?? 0;

  factory HospitalEntry({
    int? id,
    required String kind,
    required String title,
    required String content,
    int? patientId,
    int? total,
    int? paid,
    bool? locked,
    int? revision,
    String? qualification,
    String? specialization,
    String? registrationNumber,
    String? mobile,
    String? address,
    int? doctorId,
    String? ipNumber,
    String? summaryLocal,
    List<int>? doctorIds,
  }) = _HospitalEntryImpl;

  factory HospitalEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return HospitalEntry(
      id: jsonSerialization['id'] as int?,
      kind: jsonSerialization['kind'] as String,
      title: jsonSerialization['title'] as String,
      content: jsonSerialization['content'] as String,
      patientId: jsonSerialization['patientId'] as int?,
      total: jsonSerialization['total'] as int?,
      paid: jsonSerialization['paid'] as int?,
      locked: jsonSerialization['locked'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(jsonSerialization['locked']),
      revision: jsonSerialization['revision'] as int?,
      qualification: jsonSerialization['qualification'] as String?,
      specialization: jsonSerialization['specialization'] as String?,
      registrationNumber: jsonSerialization['registrationNumber'] as String?,
      mobile: jsonSerialization['mobile'] as String?,
      address: jsonSerialization['address'] as String?,
      doctorId: jsonSerialization['doctorId'] as int?,
      ipNumber: jsonSerialization['ipNumber'] as String?,
      summaryLocal: jsonSerialization['summaryLocal'] as String?,
      doctorIds: jsonSerialization['doctorIds'] == null
          ? null
          : _i2.Protocol().deserialize<List<int>>(
              jsonSerialization['doctorIds'],
            ),
    );
  }

  static final t = HospitalEntryTable();

  static const db = HospitalEntryRepository._();

  @override
  int? id;

  String kind;

  String title;

  String content;

  int? patientId;

  int total;

  int paid;

  bool locked;

  int revision;

  String? qualification;

  String? specialization;

  String? registrationNumber;

  String? mobile;

  String? address;

  int? doctorId;

  String? ipNumber;

  String? summaryLocal;

  List<int>? doctorIds;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [HospitalEntry]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  HospitalEntry copyWith({
    int? id,
    String? kind,
    String? title,
    String? content,
    int? patientId,
    int? total,
    int? paid,
    bool? locked,
    int? revision,
    String? qualification,
    String? specialization,
    String? registrationNumber,
    String? mobile,
    String? address,
    int? doctorId,
    String? ipNumber,
    String? summaryLocal,
    List<int>? doctorIds,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'HospitalEntry',
      if (id != null) 'id': id,
      'kind': kind,
      'title': title,
      'content': content,
      if (patientId != null) 'patientId': patientId,
      'total': total,
      'paid': paid,
      'locked': locked,
      'revision': revision,
      if (qualification != null) 'qualification': qualification,
      if (specialization != null) 'specialization': specialization,
      if (registrationNumber != null) 'registrationNumber': registrationNumber,
      if (mobile != null) 'mobile': mobile,
      if (address != null) 'address': address,
      if (doctorId != null) 'doctorId': doctorId,
      if (ipNumber != null) 'ipNumber': ipNumber,
      if (summaryLocal != null) 'summaryLocal': summaryLocal,
      if (doctorIds != null) 'doctorIds': doctorIds?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'HospitalEntry',
      if (id != null) 'id': id,
      'kind': kind,
      'title': title,
      'content': content,
      if (patientId != null) 'patientId': patientId,
      'total': total,
      'paid': paid,
      'locked': locked,
      'revision': revision,
      if (qualification != null) 'qualification': qualification,
      if (specialization != null) 'specialization': specialization,
      if (registrationNumber != null) 'registrationNumber': registrationNumber,
      if (mobile != null) 'mobile': mobile,
      if (address != null) 'address': address,
      if (doctorId != null) 'doctorId': doctorId,
      if (ipNumber != null) 'ipNumber': ipNumber,
      if (summaryLocal != null) 'summaryLocal': summaryLocal,
      if (doctorIds != null) 'doctorIds': doctorIds?.toJson(),
    };
  }

  static HospitalEntryInclude include() {
    return HospitalEntryInclude._();
  }

  static HospitalEntryIncludeList includeList({
    _i1.WhereExpressionBuilder<HospitalEntryTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<HospitalEntryTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<HospitalEntryTable>? orderByList,
    HospitalEntryInclude? include,
  }) {
    return HospitalEntryIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(HospitalEntry.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(HospitalEntry.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _HospitalEntryImpl extends HospitalEntry {
  _HospitalEntryImpl({
    int? id,
    required String kind,
    required String title,
    required String content,
    int? patientId,
    int? total,
    int? paid,
    bool? locked,
    int? revision,
    String? qualification,
    String? specialization,
    String? registrationNumber,
    String? mobile,
    String? address,
    int? doctorId,
    String? ipNumber,
    String? summaryLocal,
    List<int>? doctorIds,
  }) : super._(
         id: id,
         kind: kind,
         title: title,
         content: content,
         patientId: patientId,
         total: total,
         paid: paid,
         locked: locked,
         revision: revision,
         qualification: qualification,
         specialization: specialization,
         registrationNumber: registrationNumber,
         mobile: mobile,
         address: address,
         doctorId: doctorId,
         ipNumber: ipNumber,
         summaryLocal: summaryLocal,
         doctorIds: doctorIds,
       );

  /// Returns a shallow copy of this [HospitalEntry]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  HospitalEntry copyWith({
    Object? id = _Undefined,
    String? kind,
    String? title,
    String? content,
    Object? patientId = _Undefined,
    int? total,
    int? paid,
    bool? locked,
    int? revision,
    Object? qualification = _Undefined,
    Object? specialization = _Undefined,
    Object? registrationNumber = _Undefined,
    Object? mobile = _Undefined,
    Object? address = _Undefined,
    Object? doctorId = _Undefined,
    Object? ipNumber = _Undefined,
    Object? summaryLocal = _Undefined,
    Object? doctorIds = _Undefined,
  }) {
    return HospitalEntry(
      id: id is int? ? id : this.id,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      content: content ?? this.content,
      patientId: patientId is int? ? patientId : this.patientId,
      total: total ?? this.total,
      paid: paid ?? this.paid,
      locked: locked ?? this.locked,
      revision: revision ?? this.revision,
      qualification: qualification is String?
          ? qualification
          : this.qualification,
      specialization: specialization is String?
          ? specialization
          : this.specialization,
      registrationNumber: registrationNumber is String?
          ? registrationNumber
          : this.registrationNumber,
      mobile: mobile is String? ? mobile : this.mobile,
      address: address is String? ? address : this.address,
      doctorId: doctorId is int? ? doctorId : this.doctorId,
      ipNumber: ipNumber is String? ? ipNumber : this.ipNumber,
      summaryLocal: summaryLocal is String? ? summaryLocal : this.summaryLocal,
      doctorIds: doctorIds is List<int>?
          ? doctorIds
          : this.doctorIds?.map((e0) => e0).toList(),
    );
  }
}

class HospitalEntryUpdateTable extends _i1.UpdateTable<HospitalEntryTable> {
  HospitalEntryUpdateTable(super.table);

  _i1.ColumnValue<String, String> kind(String value) => _i1.ColumnValue(
    table.kind,
    value,
  );

  _i1.ColumnValue<String, String> title(String value) => _i1.ColumnValue(
    table.title,
    value,
  );

  _i1.ColumnValue<String, String> content(String value) => _i1.ColumnValue(
    table.content,
    value,
  );

  _i1.ColumnValue<int, int> patientId(int? value) => _i1.ColumnValue(
    table.patientId,
    value,
  );

  _i1.ColumnValue<int, int> total(int value) => _i1.ColumnValue(
    table.total,
    value,
  );

  _i1.ColumnValue<int, int> paid(int value) => _i1.ColumnValue(
    table.paid,
    value,
  );

  _i1.ColumnValue<bool, bool> locked(bool value) => _i1.ColumnValue(
    table.locked,
    value,
  );

  _i1.ColumnValue<int, int> revision(int value) => _i1.ColumnValue(
    table.revision,
    value,
  );

  _i1.ColumnValue<String, String> qualification(String? value) =>
      _i1.ColumnValue(
        table.qualification,
        value,
      );

  _i1.ColumnValue<String, String> specialization(String? value) =>
      _i1.ColumnValue(
        table.specialization,
        value,
      );

  _i1.ColumnValue<String, String> registrationNumber(String? value) =>
      _i1.ColumnValue(
        table.registrationNumber,
        value,
      );

  _i1.ColumnValue<String, String> mobile(String? value) => _i1.ColumnValue(
    table.mobile,
    value,
  );

  _i1.ColumnValue<String, String> address(String? value) => _i1.ColumnValue(
    table.address,
    value,
  );

  _i1.ColumnValue<int, int> doctorId(int? value) => _i1.ColumnValue(
    table.doctorId,
    value,
  );

  _i1.ColumnValue<String, String> ipNumber(String? value) => _i1.ColumnValue(
    table.ipNumber,
    value,
  );

  _i1.ColumnValue<String, String> summaryLocal(String? value) =>
      _i1.ColumnValue(
        table.summaryLocal,
        value,
      );

  _i1.ColumnValue<List<int>, List<int>> doctorIds(List<int>? value) =>
      _i1.ColumnValue(
        table.doctorIds,
        value,
      );
}

class HospitalEntryTable extends _i1.Table<int?> {
  HospitalEntryTable({super.tableRelation})
    : super(tableName: 'hospital_entry') {
    updateTable = HospitalEntryUpdateTable(this);
    kind = _i1.ColumnString(
      'kind',
      this,
    );
    title = _i1.ColumnString(
      'title',
      this,
    );
    content = _i1.ColumnString(
      'content',
      this,
    );
    patientId = _i1.ColumnInt(
      'patientId',
      this,
    );
    total = _i1.ColumnInt(
      'total',
      this,
      hasDefault: true,
    );
    paid = _i1.ColumnInt(
      'paid',
      this,
      hasDefault: true,
    );
    locked = _i1.ColumnBool(
      'locked',
      this,
      hasDefault: true,
    );
    revision = _i1.ColumnInt(
      'revision',
      this,
      hasDefault: true,
    );
    qualification = _i1.ColumnString(
      'qualification',
      this,
    );
    specialization = _i1.ColumnString(
      'specialization',
      this,
    );
    registrationNumber = _i1.ColumnString(
      'registrationNumber',
      this,
    );
    mobile = _i1.ColumnString(
      'mobile',
      this,
    );
    address = _i1.ColumnString(
      'address',
      this,
    );
    doctorId = _i1.ColumnInt(
      'doctorId',
      this,
    );
    ipNumber = _i1.ColumnString(
      'ipNumber',
      this,
    );
    summaryLocal = _i1.ColumnString(
      'summaryLocal',
      this,
    );
    doctorIds = _i1.ColumnSerializable<List<int>>(
      'doctorIds',
      this,
    );
  }

  late final HospitalEntryUpdateTable updateTable;

  late final _i1.ColumnString kind;

  late final _i1.ColumnString title;

  late final _i1.ColumnString content;

  late final _i1.ColumnInt patientId;

  late final _i1.ColumnInt total;

  late final _i1.ColumnInt paid;

  late final _i1.ColumnBool locked;

  late final _i1.ColumnInt revision;

  late final _i1.ColumnString qualification;

  late final _i1.ColumnString specialization;

  late final _i1.ColumnString registrationNumber;

  late final _i1.ColumnString mobile;

  late final _i1.ColumnString address;

  late final _i1.ColumnInt doctorId;

  late final _i1.ColumnString ipNumber;

  late final _i1.ColumnString summaryLocal;

  late final _i1.ColumnSerializable<List<int>> doctorIds;

  @override
  List<_i1.Column> get columns => [
    id,
    kind,
    title,
    content,
    patientId,
    total,
    paid,
    locked,
    revision,
    qualification,
    specialization,
    registrationNumber,
    mobile,
    address,
    doctorId,
    ipNumber,
    summaryLocal,
    doctorIds,
  ];
}

class HospitalEntryInclude extends _i1.IncludeObject {
  HospitalEntryInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => HospitalEntry.t;
}

class HospitalEntryIncludeList extends _i1.IncludeList {
  HospitalEntryIncludeList._({
    _i1.WhereExpressionBuilder<HospitalEntryTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(HospitalEntry.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => HospitalEntry.t;
}

class HospitalEntryRepository {
  const HospitalEntryRepository._();

  /// Returns a list of [HospitalEntry]s matching the given query parameters.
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
  Future<List<HospitalEntry>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<HospitalEntryTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<HospitalEntryTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<HospitalEntryTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<HospitalEntry>(
      where: where?.call(HospitalEntry.t),
      orderBy: orderBy?.call(HospitalEntry.t),
      orderByList: orderByList?.call(HospitalEntry.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [HospitalEntry] matching the given query parameters.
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
  Future<HospitalEntry?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<HospitalEntryTable>? where,
    int? offset,
    _i1.OrderByBuilder<HospitalEntryTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<HospitalEntryTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<HospitalEntry>(
      where: where?.call(HospitalEntry.t),
      orderBy: orderBy?.call(HospitalEntry.t),
      orderByList: orderByList?.call(HospitalEntry.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [HospitalEntry] by its [id] or null if no such row exists.
  Future<HospitalEntry?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<HospitalEntry>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [HospitalEntry]s in the list and returns the inserted rows.
  ///
  /// The returned [HospitalEntry]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<HospitalEntry>> insert(
    _i1.DatabaseSession session,
    List<HospitalEntry> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<HospitalEntry>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [HospitalEntry] and returns the inserted row.
  ///
  /// The returned [HospitalEntry] will have its `id` field set.
  Future<HospitalEntry> insertRow(
    _i1.DatabaseSession session,
    HospitalEntry row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<HospitalEntry>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [HospitalEntry]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<HospitalEntry>> update(
    _i1.DatabaseSession session,
    List<HospitalEntry> rows, {
    _i1.ColumnSelections<HospitalEntryTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<HospitalEntry>(
      rows,
      columns: columns?.call(HospitalEntry.t),
      transaction: transaction,
    );
  }

  /// Updates a single [HospitalEntry]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<HospitalEntry> updateRow(
    _i1.DatabaseSession session,
    HospitalEntry row, {
    _i1.ColumnSelections<HospitalEntryTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<HospitalEntry>(
      row,
      columns: columns?.call(HospitalEntry.t),
      transaction: transaction,
    );
  }

  /// Updates a single [HospitalEntry] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<HospitalEntry?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<HospitalEntryUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<HospitalEntry>(
      id,
      columnValues: columnValues(HospitalEntry.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [HospitalEntry]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<HospitalEntry>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<HospitalEntryUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<HospitalEntryTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<HospitalEntryTable>? orderBy,
    _i1.OrderByListBuilder<HospitalEntryTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<HospitalEntry>(
      columnValues: columnValues(HospitalEntry.t.updateTable),
      where: where(HospitalEntry.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(HospitalEntry.t),
      orderByList: orderByList?.call(HospitalEntry.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [HospitalEntry]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<HospitalEntry>> delete(
    _i1.DatabaseSession session,
    List<HospitalEntry> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<HospitalEntry>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [HospitalEntry].
  Future<HospitalEntry> deleteRow(
    _i1.DatabaseSession session,
    HospitalEntry row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<HospitalEntry>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<HospitalEntry>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<HospitalEntryTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<HospitalEntry>(
      where: where(HospitalEntry.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<HospitalEntryTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<HospitalEntry>(
      where: where?.call(HospitalEntry.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [HospitalEntry] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<HospitalEntryTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<HospitalEntry>(
      where: where(HospitalEntry.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
