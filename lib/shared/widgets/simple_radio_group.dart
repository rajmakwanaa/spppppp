import 'package:flutter/material.dart';

/// A simple wrapper widget for radio button groups
class SimpleRadioGroup<T> extends StatelessWidget {
  final T groupValue;
  final ValueChanged<T?>? onChanged;
  final Widget child;

  const SimpleRadioGroup({
    super.key,
    required this.groupValue,
    required this.onChanged,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return child;
  }
}
