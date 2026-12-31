// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/widgets/labeled_field.dart';

class ReferenceRange {
  static const number = r'[+-]?(?:\d+(?:\.\d*)?|\.\d+)';
  static final interval = RegExp(
    '^\\s*($number)\\s*[-\\u2013]\\s*($number)\\s*\$',
  );
  final String original;
  String min = '', max = '';
  ReferenceRange(this.original) {
    final match = interval.firstMatch(original);
    if (match != null) {
      min = match[1]!;
      max = match[2]!;
    }
  }
  String? get error {
    if (min.isEmpty && max.isEmpty) return null;
    final valid = RegExp('^$number\$');
    if (!valid.hasMatch(min) || !valid.hasMatch(max)) {
      return 'Enter both limits as numbers.';
    }
    if (double.parse(min) > double.parse(max)) {
      return 'Minimum cannot exceed maximum.';
    }
    return null;
  }

  String get value {
    final match = interval.firstMatch(original);
    if (min == (match?[1] ?? '') && max == (match?[2] ?? '')) return original;
    return min.isEmpty ? '' : '$min \u2013 $max';
  }
}

class RangeFields extends StatelessWidget {
  const RangeFields(this.range, {super.key});
  final ReferenceRange range;
  @override
  Widget build(BuildContext context) =>
      CompactRangeFields(range, labeled: true);
}

class CompactRangeFields extends StatelessWidget {
  const CompactRangeFields(this.range, {this.labeled = false, super.key});
  final ReferenceRange range;
  final bool labeled;

  @override
  Widget build(BuildContext context) {
    Widget input(
      String label,
      String hint,
      String value,
      ValueChanged<String> update,
    ) {
      final field = TextFormField(
        initialValue: value,
        style: labeled ? null : const TextStyle(fontSize: 14),
        textAlignVertical: TextAlignVertical.center,
        keyboardType: const TextInputType.numberWithOptions(
          decimal: true,
          signed: true,
        ),
        decoration: labeled
            ? const InputDecoration()
            : InputDecoration(
                constraints: const BoxConstraints.tightFor(height: 44),
                fillColor: Colors.white,
                hintText: hint,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 12,
                ),
              ),
        onChanged: (v) => update(v.trim()),
      );
      return Expanded(
        child: labeled
            ? LabeledField(label, field)
            : Semantics(
                label: label,
                child: SizedBox(height: 44, child: field),
              ),
      );
    }

    return Row(
      children: [
        input('Minimum Range', 'Min', range.min, (v) => range.min = v),
        const SizedBox(width: 8),
        input('Maximum Range', 'Max', range.max, (v) => range.max = v),
      ],
    );
  }
}
