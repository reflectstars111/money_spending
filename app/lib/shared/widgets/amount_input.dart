import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A specialized text field for entering monetary amounts.
class AmountInput extends StatelessWidget {
  final TextEditingController controller;
  final String? label;
  final String? hint;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final bool autofocus;

  const AmountInput({
    super.key,
    required this.controller,
    this.label,
    this.hint,
    this.focusNode,
    this.onChanged,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
      decoration: InputDecoration(
        labelText: label ?? '金额',
        hintText: hint ?? '0.00',
        prefixText: '¥ ',
        prefixStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
      style: Theme.of(context).textTheme.headlineMedium,
      onChanged: onChanged,
    );
  }
}
