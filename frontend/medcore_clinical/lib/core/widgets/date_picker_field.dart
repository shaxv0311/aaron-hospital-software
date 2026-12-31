import 'package:medcore_clinical/core/widgets/labeled_field.dart';
// GetX 4 uses the Flutter SDK Material types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/date_formatter.dart';

/// Reusable read-only calendar date picker field formatting dates as `dd MMM yyyy`.
class AppDatePickerField extends StatefulWidget {
  const AppDatePickerField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.initialDate,
    this.helpText = 'Select Date',
    this.hintText = 'dd MMM yyyy',
    this.allowClear = false,
    this.compact = false,
    this.errorText,
    this.enabled = true,
    this.fieldKey,
    super.key,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final DateTime? initialDate;
  final String helpText;
  final String hintText;
  final bool allowClear;
  final bool compact;
  final String? errorText;
  final bool enabled;
  final Key? fieldKey;

  @override
  State<AppDatePickerField> createState() => _AppDatePickerFieldState();
}

class _AppDatePickerFieldState extends State<AppDatePickerField> {
  late final TextEditingController _controller = TextEditingController(
    text: _formatted(widget.value),
  );

  String _formatted(DateTime? date) =>
      date == null ? '' : AppDateFormatter.format(date);

  @override
  void didUpdateWidget(AppDatePickerField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextText = _formatted(widget.value);
    if (_controller.text != nextText) {
      _controller.text = nextText;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openCalendar() async {
    if (!widget.enabled) return;
    final minDate = widget.firstDate ?? DateTime(1900);
    final maxDate = widget.lastDate ?? DateTime(2100, 12, 31);
    final seed = widget.value ?? widget.initialDate ?? DateTime.now();
    var initial = DateTime(seed.year, seed.month, seed.day);
    if (initial.isBefore(minDate)) initial = minDate;
    if (initial.isAfter(maxDate)) initial = maxDate;

    final picked = await showDatePicker(
      context: context,
      helpText: widget.helpText,
      initialDate: initial,
      firstDate: minDate,
      lastDate: maxDate,
      cancelText: 'Cancel',
      confirmText: 'OK',
    );
    if (!mounted || picked == null) return;
    widget.onChanged(DateTime.utc(picked.year, picked.month, picked.day));
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter): _openCalendar,
        const SingleActivator(LogicalKeyboardKey.space): _openCalendar,
      },
      child: LabeledField(
        widget.label,
        TextFormField(
          key: widget.fieldKey,
          controller: _controller,
          readOnly: true,
          enabled: widget.enabled,
          enableInteractiveSelection: false,
          onTap: _openCalendar,
          decoration: InputDecoration(
            constraints: widget.compact
                ? const BoxConstraints.tightFor(height: 40)
                : null,
            contentPadding: widget.compact
                ? const EdgeInsets.symmetric(horizontal: 8, vertical: 8)
                : null,
            suffixIconConstraints: widget.compact
                ? const BoxConstraints(maxHeight: 40)
                : null,
            hintText: widget.value == null ? widget.hintText : null,
            errorText: widget.errorText,
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.allowClear && widget.value != null && widget.enabled)
                  IconButton(
                    visualDensity: widget.compact ? VisualDensity.compact : null,
                    padding: widget.compact ? EdgeInsets.zero : null,
                    tooltip: 'Clear ${widget.label}',
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => widget.onChanged(null),
                  ),
                IconButton(
                  visualDensity: widget.compact ? VisualDensity.compact : null,
                  padding: widget.compact ? EdgeInsets.zero : null,
                  tooltip: 'Open calendar for ${widget.label}',
                  icon: const Icon(Icons.calendar_month_outlined),
                  onPressed: widget.enabled ? _openCalendar : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
