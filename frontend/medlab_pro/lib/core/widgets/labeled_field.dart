// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class LabeledField extends StatelessWidget {
  const LabeledField(this.label, this.child, {super.key});
  final String label;
  final Widget child;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text.rich(
        TextSpan(
          text: label.endsWith(' *')
              ? label.substring(0, label.length - 2)
              : label,
          children: [
            if (label.endsWith(' *'))
              const TextSpan(
                text: ' *',
                style: TextStyle(color: Color(0xffba1a1a)),
              ),
          ],
        ),
        style: const TextStyle(
          fontSize: 13,
          height: 1.25,
          fontWeight: FontWeight.w600,
          color: Color(0xff294744),
        ),
      ),
      const SizedBox(height: 5),
      child,
    ],
  );
}
