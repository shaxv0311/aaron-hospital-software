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

abstract class Patient
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  Patient._({
    this.id,
    required this.name,
    required this.age,
    required this.unit,
    required this.sex,
    required this.mobile,
    required this.address,
    required this.year,
    int? serial,
    int? revision,
    bool? archived,
  }) : serial = serial ?? 0,
       revision = revision ?? 0,
       archived = archived ?? false;

  factory Patient({
    int? id,
    required String name,
    required int age,
    required String unit,
    required String sex,
    required String mobile,
    required String address,
    required int year,
    int? serial,
    int? revision,
    bool? archived,
  }) = _PatientImpl;

  factory Patient.fromJson(Map<String, dynamic> jsonSerialization) {
    return Patient(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      age: jsonSerialization['age'] as int,
      unit: jsonSerialization['unit'] as String,
      sex: jsonSerialization['sex'] as String,
      mobile: jsonSerialization['mobile'] as String,
      address: jsonSerialization['address'] as String,
      year: jsonSerialization['year'] as int,
      serial: jsonSerialization['serial'] as int?,
      revision: jsonSerialization['revision'] as int?,
      archived: jsonSerialization['archived'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(jsonSerialization['archived']),
    );
  }

  static final t = PatientTable();

  static const db = PatientRepository._();

  @override
  int? id;

  String name;

  int age;

  String unit;

  String sex;

  String mobile;

  String address;

  int year;

  int serial;

  int revision;

  bool archived;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [Patient]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Patient copyWith({
    int? id,
    String? name,
    int? age,
    String? unit,
    String? sex,
    String? mobile,
    String? address,
    int? year,
    int? serial,
    int? revision,
    bool? archived,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Patient',
      if (id != null) 'id': id,
      'name': name,
      'age': age,
      'unit': unit,
      'sex': sex,
      'mobile': mobile,
      'address': address,
      'year': year,
      'serial': serial,
      'revision': revision,
      'archived': archived,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Patient',
      if (id != null) 'id': id,
      'name': name,
      'age': age,
      'unit': unit,
      'sex': sex,
      'mobile': mobile,
      'address': address,
      'year': year,
      'serial': serial,
      'revision': revision,
      'archived': archived,
    };
  }

  static PatientInclude include() {
    return PatientInclude._();
  }

  static PatientIncludeList includeList({
    _i1.WhereExpressionBuilder<PatientTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<PatientTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<PatientTable>? orderByList,
    PatientInclude? include,
  }) {
    return PatientIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Patient.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(Patient.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PatientImpl extends Patient {
  _PatientImpl({
    int? id,
    required String name,
    required int age,
    required String unit,
    required String sex,
    required String mobile,
    required String address,
    required int year,
    int? serial,
    int? revision,
    bool? archived,
  }) : super._(
         id: id,
         name: name,
         age: age,
         unit: unit,
         sex: sex,
         mobile: mobile,
         address: address,
         year: year,
         serial: serial,
         revision: revision,
         archived: archived,
       );

  /// Returns a shallow copy of this [Patient]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Patient copyWith({
    Object? id = _Undefined,
    String? name,
    int? age,
    String? unit,
    String? sex,
    String? mobile,
    String? address,
    int? year,
    int? serial,
    int? revision,
    bool? archived,
  }) {
    return Patient(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      unit: unit ?? this.unit,
      sex: sex ?? this.sex,
      mobile: mobile ?? this.mobile,
      address: address ?? this.address,
      year: year ?? this.year,
      serial: serial ?? this.serial,
      revision: revision ?? this.revision,
      archived: archived ?? this.archived,
    );
  }
}

class PatientUpdateTable extends _i1.UpdateTable<PatientTable> {
  PatientUpdateTable(super.table);

  _i1.ColumnValue<String, String> name(String value) => _i1.ColumnValue(
    table.name,
    value,
  );

  _i1.ColumnValue<int, int> age(int value) => _i1.ColumnValue(
    table.age,
    value,
  );

  _i1.ColumnValue<String, String> unit(String value) => _i1.ColumnValue(
    table.unit,
    value,
  );

  _i1.ColumnValue<String, String> sex(String value) => _i1.ColumnValue(
    table.sex,
    value,
  );

  _i1.ColumnValue<String, String> mobile(String value) => _i1.ColumnValue(
    table.mobile,
    value,
  );

  _i1.ColumnValue<String, String> address(String value) => _i1.ColumnValue(
    table.address,
    value,
  );

  _i1.ColumnValue<int, int> year(int value) => _i1.ColumnValue(
    table.year,
    value,
  );

  _i1.ColumnValue<int, int> serial(int value) => _i1.ColumnValue(
    table.serial,
    value,
  );

  _i1.ColumnValue<int, int> revision(int value) => _i1.ColumnValue(
    table.revision,
    value,
  );

  _i1.ColumnValue<bool, bool> archived(bool value) => _i1.ColumnValue(
    table.archived,
    value,
  );
}

class PatientTable extends _i1.Table<int?> {
  PatientTable({super.tableRelation}) : super(tableName: 'hospital_patient') {
    updateTable = PatientUpdateTable(this);
    name = _i1.ColumnString(
      'name',
      this,
    );
    age = _i1.ColumnInt(
      'age',
      this,
    );
    unit = _i1.ColumnString(
      'unit',
      this,
    );
    sex = _i1.ColumnString(
      'sex',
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
    year = _i1.ColumnInt(
      'year',
      this,
    );
    serial = _i1.ColumnInt(
      'serial',
      this,
      hasDefault: true,
    );
    revision = _i1.ColumnInt(
      'revision',
      this,
      hasDefault: true,
    );
    archived = _i1.ColumnBool(
      'archived',
      this,
      hasDefault: true,
    );
  }

  late final PatientUpdateTable updateTable;

  late final _i1.ColumnString name;

  late final _i1.ColumnInt age;

  late final _i1.ColumnString unit;

  late final _i1.ColumnString sex;

  late final _i1.ColumnString mobile;

  late final _i1.ColumnString address;

  late final _i1.ColumnInt year;

  late final _i1.ColumnInt serial;

  late final _i1.ColumnInt revision;

  late final _i1.ColumnBool archived;

  @override
  List<_i1.Column> get columns => [
    id,
    name,
    age,
    unit,
    sex,
    mobile,
    address,
    year,
    serial,
    revision,
    archived,
  ];
}

class PatientInclude extends _i1.IncludeObject {
  PatientInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => Patient.t;
}

class PatientIncludeList extends _i1.IncludeList {
  PatientIncludeList._({
    _i1.WhereExpressionBuilder<PatientTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Patient.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => Patient.t;
}

class PatientRepository {
  const PatientRepository._();

  /// Returns a list of [Patient]s matching the given query parameters.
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
  Future<List<Patient>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<PatientTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<PatientTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<PatientTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Patient>(
      where: where?.call(Patient.t),
      orderBy: orderBy?.call(Patient.t),
      orderByList: orderByList?.call(Patient.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [Patient] matching the given query parameters.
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
  Future<Patient?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<PatientTable>? where,
    int? offset,
    _i1.OrderByBuilder<PatientTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<PatientTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Patient>(
      where: where?.call(Patient.t),
      orderBy: orderBy?.call(Patient.t),
      orderByList: orderByList?.call(Patient.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Patient] by its [id] or null if no such row exists.
  Future<Patient?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Patient>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Patient]s in the list and returns the inserted rows.
  ///
  /// The returned [Patient]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<Patient>> insert(
    _i1.DatabaseSession session,
    List<Patient> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<Patient>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [Patient] and returns the inserted row.
  ///
  /// The returned [Patient] will have its `id` field set.
  Future<Patient> insertRow(
    _i1.DatabaseSession session,
    Patient row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<Patient>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [Patient]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<Patient>> update(
    _i1.DatabaseSession session,
    List<Patient> rows, {
    _i1.ColumnSelections<PatientTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<Patient>(
      rows,
      columns: columns?.call(Patient.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Patient]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Patient> updateRow(
    _i1.DatabaseSession session,
    Patient row, {
    _i1.ColumnSelections<PatientTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<Patient>(
      row,
      columns: columns?.call(Patient.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Patient] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Patient?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<PatientUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<Patient>(
      id,
      columnValues: columnValues(Patient.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Patient]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<Patient>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<PatientUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<PatientTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<PatientTable>? orderBy,
    _i1.OrderByListBuilder<PatientTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<Patient>(
      columnValues: columnValues(Patient.t.updateTable),
      where: where(Patient.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Patient.t),
      orderByList: orderByList?.call(Patient.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [Patient]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<Patient>> delete(
    _i1.DatabaseSession session,
    List<Patient> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<Patient>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [Patient].
  Future<Patient> deleteRow(
    _i1.DatabaseSession session,
    Patient row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Patient>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<Patient>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<PatientTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<Patient>(
      where: where(Patient.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<PatientTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<Patient>(
      where: where?.call(Patient.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Patient] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<PatientTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Patient>(
      where: where(Patient.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
