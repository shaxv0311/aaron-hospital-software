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
import 'package:aaron_hospital_client/src/protocol/protocol.dart' as _i2;

abstract class HospitalEntry implements _i1.SerializableModel {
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

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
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
