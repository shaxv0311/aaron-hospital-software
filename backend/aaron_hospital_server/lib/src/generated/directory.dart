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
import 'patient.dart' as _i2;
import 'report.dart' as _i3;
import 'package:aaron_hospital_server/src/generated/protocol.dart' as _i4;

abstract class DirectoryResult
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  DirectoryResult._({
    required this.patients,
    required this.reports,
    required this.latest,
    required this.total,
  });

  factory DirectoryResult({
    required List<_i2.Patient> patients,
    required List<_i3.LabReport> reports,
    required Map<String, DateTime> latest,
    required int total,
  }) = _DirectoryResultImpl;

  factory DirectoryResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return DirectoryResult(
      patients: _i4.Protocol().deserialize<List<_i2.Patient>>(
        jsonSerialization['patients'],
      ),
      reports: _i4.Protocol().deserialize<List<_i3.LabReport>>(
        jsonSerialization['reports'],
      ),
      latest: _i4.Protocol().deserialize<Map<String, DateTime>>(
        jsonSerialization['latest'],
      ),
      total: jsonSerialization['total'] as int,
    );
  }

  List<_i2.Patient> patients;

  List<_i3.LabReport> reports;

  Map<String, DateTime> latest;

  int total;

  /// Returns a shallow copy of this [DirectoryResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  DirectoryResult copyWith({
    List<_i2.Patient>? patients,
    List<_i3.LabReport>? reports,
    Map<String, DateTime>? latest,
    int? total,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DirectoryResult',
      'patients': patients.toJson(valueToJson: (v) => v.toJson()),
      'reports': reports.toJson(valueToJson: (v) => v.toJson()),
      'latest': latest.toJson(valueToJson: (v) => v.toJson()),
      'total': total,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DirectoryResult',
      'patients': patients.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'reports': reports.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'latest': latest.toJson(valueToJson: (v) => v.toJson()),
      'total': total,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _DirectoryResultImpl extends DirectoryResult {
  _DirectoryResultImpl({
    required List<_i2.Patient> patients,
    required List<_i3.LabReport> reports,
    required Map<String, DateTime> latest,
    required int total,
  }) : super._(
         patients: patients,
         reports: reports,
         latest: latest,
         total: total,
       );

  /// Returns a shallow copy of this [DirectoryResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  DirectoryResult copyWith({
    List<_i2.Patient>? patients,
    List<_i3.LabReport>? reports,
    Map<String, DateTime>? latest,
    int? total,
  }) {
    return DirectoryResult(
      patients: patients ?? this.patients.map((e0) => e0.copyWith()).toList(),
      reports: reports ?? this.reports.map((e0) => e0.copyWith()).toList(),
      latest:
          latest ??
          this.latest.map(
            (
              key0,
              value0,
            ) => MapEntry(
              key0,
              value0,
            ),
          ),
      total: total ?? this.total,
    );
  }
}
