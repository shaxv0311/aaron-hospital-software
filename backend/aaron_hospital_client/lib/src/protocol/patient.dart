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

abstract class Patient implements _i1.SerializableModel {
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

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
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
