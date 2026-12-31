import 'package:serverpod/serverpod.dart';
import 'generated/protocol.dart';

abstract class HospitalEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<void> authorize(
    Session s, {
    bool doctor = false,
    bool lab = false,
  }) async {
    final identity = s.authenticated?.userIdentifier;
    if (identity == null) throw StateError('Login required');
    final staff = await Staff.db.findFirstRow(
      s,
      where: (t) => t.identity.equals(identity),
    );
    if (staff == null ||
        !(staff.doctor || staff.lab) ||
        doctor && !staff.doctor ||
        lab && !staff.lab) {
      throw StateError('Access denied');
    }
  }
}
