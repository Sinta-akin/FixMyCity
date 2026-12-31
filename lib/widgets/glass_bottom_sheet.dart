// FixMyStreet — Draggable Glass Bottom Sheet
// ponytail: reusable sheet with snap points for map detail browsing

import 'dart:ui';
import 'package:flutter/material.dart';

class GlassBottomSheet extends StatelessWidget {
  const GlassBottomSheet({
    super.key,
    required this.child,
    this.initialChildSize = 0.45,
    this.minChildSize = 0.25,
    this.maxChildSize = 0.95,
  });
  final Widget child;
  final double initialChildSize;
  final double minChildSize;
  final double maxChildSize;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(24),
        topRight: Radius.circular(24),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.90),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            border: Border.all(color: const Color(0x0D000000), width: 0.5),
          ),
          child: child,
        ),
      ),
    );
  }

  static void show(
    BuildContext context, {
    required WidgetBuilder builder,
    double initialChildSize = 0.45,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => GlassBottomSheet(
        initialChildSize: initialChildSize,
        child: builder(context),
      ),
    );
  }
}
