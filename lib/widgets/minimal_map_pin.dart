// FixMyStreet — Minimal Map Pin
// ponytail: semantic severity-colored pin marker

import 'package:flutter/material.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/core/theme/theme_extension.dart';

class MinimalMapPin extends StatelessWidget {
  const MinimalMapPin({super.key, required this.report, required this.onTap});
  final IssueReport report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.fixTheme;
    final color = report.severityLevel.colorEn;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.report_outlined,
              size: 16,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: theme.hairlineBorder, width: 0.5),
            ),
            child: Text(
              report.shortTicketId,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: theme.darkBackground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
