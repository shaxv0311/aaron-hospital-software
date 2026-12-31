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

import 'package:serverpod_client/serverpod_client.dart' as _i1;

abstract class LabReport implements _i1.SerializableModel {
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

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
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
