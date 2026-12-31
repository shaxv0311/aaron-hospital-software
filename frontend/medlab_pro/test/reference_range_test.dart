import 'package:flutter_test/flutter_test.dart';
import 'package:medlab_pro/features/registry/presentation/reference_range.dart';

void main() {
  test('Numeric intervals preserve precision and zero', () {
    final range = ReferenceRange('0 - 11.0');
    expect(range.min, '0');
    expect(range.max, '11.0');
    expect(range.value, '0 \u2013 11.0');
    range.min = '4.5';
    expect(range.value, '4.5 \u2013 11.0');
    expect(range.error, isNull);
    range.max = '4.4';
    expect(range.error, isNotNull);
    range.max = '';
    expect(range.error, isNotNull);
  });
  test('Text, age-specific and empty ranges survive unchanged', () {
    for (final text in [
      'Negative',
      'Non-reactive',
      'Child: 1 - 3, Adult: 2 - 4',
      '',
    ]) {
      final range = ReferenceRange(text);
      expect(range.error, isNull);
      expect(range.value, text);
    }
  });
}
