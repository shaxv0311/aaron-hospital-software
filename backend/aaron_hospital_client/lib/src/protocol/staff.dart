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

abstract class Staff implements _i1.SerializableModel {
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

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String identity;

  bool doctor;

  bool lab;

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
