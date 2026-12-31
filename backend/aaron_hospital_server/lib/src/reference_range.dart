// Existing qualitative ranges remain free text. Validate complete numeric intervals.
bool validRange(Object? value) {
  if (value is! String) return false;
  final match = RegExp(
    r'^\s*([+-]?(?:\d+(?:\.\d*)?|\.\d+))\s*[-\u2013]\s*([+-]?(?:\d+(?:\.\d*)?|\.\d+))\s*$',
  ).firstMatch(value);
  return match == null || double.parse(match[1]!) <= double.parse(match[2]!);
}
