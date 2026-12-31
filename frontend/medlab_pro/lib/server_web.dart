import 'package:flutter/foundation.dart';

String deploymentUrl() =>
    kReleaseMode ? Uri.base.resolve('/api/').toString() : '';
