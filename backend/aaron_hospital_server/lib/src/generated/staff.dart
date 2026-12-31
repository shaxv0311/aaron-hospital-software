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

abstract class Staff implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  Staff._({
    this.id,
    required this.identity,
    required this.doctor,
    required this.lab,
  });

  factory Staff({
    int? id,
    required String identity,
    required bool doctor,
    required bool lab,
  }) = _StaffImpl;

  factory Staff.fromJson(Map<String, dynamic> jsonSerialization) {
    return Staff(
      id: jsonSerialization['id'] as int?,
      identity: jsonSerialization['identity'] as String,
      doctor: _i1.BoolJsonExtension.fromJson(jsonSerialization['doctor']),
      lab: _i1.BoolJsonExtension.fromJson(jsonSerialization['lab']),
    );
  }

  static final t = StaffTable();

  static const db = StaffRepository._();

  @override
  int? id;

  String identity;

  bool doctor;

  bool lab;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [Staff]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Staff copyWith({
    int? id,
    String? identity,
    bool? doctor,
    bool? lab,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Staff',
      if (id != null) 'id': id,
      'identity': identity,
      'doctor': doctor,
      'lab': lab,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Staff',
      if (id != null) 'id': id,
      'identity': identity,
      'doctor': doctor,
      'lab': lab,
    };
  }

  static StaffInclude include() {
    return StaffInclude._();
  }

  static StaffIncludeList includeList({
    _i1.WhereExpressionBuilder<StaffTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<StaffTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<StaffTable>? orderByList,
    StaffInclude? include,
  }) {
    return StaffIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Staff.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(Staff.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StaffImpl extends Staff {
  _StaffImpl({
    int? id,
    required String identity,
    required bool doctor,
    required bool lab,
  }) : super._(
         id: id,
         identity: identity,
         doctor: doctor,
         lab: lab,
       );

  /// Returns a shallow copy of this [Staff]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Staff copyWith({
    Object? id = _Undefined,
    String? identity,
    bool? doctor,
    bool? lab,
  }) {
    return Staff(
      id: id is int? ? id : this.id,
      identity: identity ?? this.identity,
      doctor: doctor ?? this.doctor,
      lab: lab ?? this.lab,
    );
  }
}

class StaffUpdateTable extends _i1.UpdateTable<StaffTable> {
  StaffUpdateTable(super.table);

  _i1.ColumnValue<String, String> identity(String value) => _i1.ColumnValue(
    table.identity,
    value,
  );

  _i1.ColumnValue<bool, bool> doctor(bool value) => _i1.ColumnValue(
    table.doctor,
    value,
  );

  _i1.ColumnValue<bool, bool> lab(bool value) => _i1.ColumnValue(
    table.lab,
    value,
  );
}

class StaffTable extends _i1.Table<int?> {
  StaffTable({super.tableRelation}) : super(tableName: 'hospital_staff') {
    updateTable = StaffUpdateTable(this);
    identity = _i1.ColumnString(
      'identity',
      this,
    );
    doctor = _i1.ColumnBool(
      'doctor',
      this,
    );
    lab = _i1.ColumnBool(
      'lab',
      this,
    );
  }

  late final StaffUpdateTable updateTable;

  late final _i1.ColumnString identity;

  late final _i1.ColumnBool doctor;

  late final _i1.ColumnBool lab;

  @override
  List<_i1.Column> get columns => [
    id,
    identity,
    doctor,
    lab,
  ];
}

class StaffInclude extends _i1.IncludeObject {
  StaffInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => Staff.t;
}

class StaffIncludeList extends _i1.IncludeList {
  StaffIncludeList._({
    _i1.WhereExpressionBuilder<StaffTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Staff.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => Staff.t;
}

class StaffRepository {
  const StaffRepository._();

  /// Returns a list of [Staff]s matching the given query parameters.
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
  Future<List<Staff>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<StaffTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<StaffTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<StaffTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Staff>(
      where: where?.call(Staff.t),
      orderBy: orderBy?.call(Staff.t),
      orderByList: orderByList?.call(Staff.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [Staff] matching the given query parameters.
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
  Future<Staff?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<StaffTable>? where,
    int? offset,
    _i1.OrderByBuilder<StaffTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<StaffTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Staff>(
      where: where?.call(Staff.t),
      orderBy: orderBy?.call(Staff.t),
      orderByList: orderByList?.call(Staff.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Staff] by its [id] or null if no such row exists.
  Future<Staff?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Staff>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Staff]s in the list and returns the inserted rows.
  ///
  /// The returned [Staff]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<Staff>> insert(
    _i1.DatabaseSession session,
    List<Staff> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<Staff>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [Staff] and returns the inserted row.
  ///
  /// The returned [Staff] will have its `id` field set.
  Future<Staff> insertRow(
    _i1.DatabaseSession session,
    Staff row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<Staff>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [Staff]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<Staff>> update(
    _i1.DatabaseSession session,
    List<Staff> rows, {
    _i1.ColumnSelections<StaffTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<Staff>(
      rows,
      columns: columns?.call(Staff.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Staff]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Staff> updateRow(
    _i1.DatabaseSession session,
    Staff row, {
    _i1.ColumnSelections<StaffTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<Staff>(
      row,
      columns: columns?.call(Staff.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Staff] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Staff?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<StaffUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<Staff>(
      id,
      columnValues: columnValues(Staff.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Staff]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<Staff>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<StaffUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<StaffTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<StaffTable>? orderBy,
    _i1.OrderByListBuilder<StaffTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<Staff>(
      columnValues: columnValues(Staff.t.updateTable),
      where: where(Staff.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Staff.t),
      orderByList: orderByList?.call(Staff.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [Staff]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<Staff>> delete(
    _i1.DatabaseSession session,
    List<Staff> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<Staff>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [Staff].
  Future<Staff> deleteRow(
    _i1.DatabaseSession session,
    Staff row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Staff>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<Staff>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<StaffTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<Staff>(
      where: where(Staff.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<StaffTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<Staff>(
      where: where?.call(Staff.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Staff] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<StaffTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Staff>(
      where: where(Staff.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
