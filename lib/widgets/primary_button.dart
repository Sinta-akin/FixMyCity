// FixMyStreet — Primary Button (filled, Apple-style)
// ponytail: stateless, full-width or shrink-wrap

import 'package:flutter/material.dart';
import 'package:fixmycity/core/theme/theme_extension.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.enabled = true,
    this.fullWidth = true,
  });
  final String label;
  final VoidCallback onPressed;
  final bool enabled;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final theme = context.fixTheme;
    final button = ElevatedButton(
      onPressed: enabled ? onPressed : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: enabled ? theme.systemBlue : theme.systemGrayLight,
        foregroundColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.transparent,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      ),
      child: Text(label),
    );
    if (fullWidth) return button;
    return SizedBox(width: double.minPositive, child: button);
  }
}
