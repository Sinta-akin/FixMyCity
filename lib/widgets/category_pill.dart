// FixMyStreet — Category Pill (segmented filter)
// ponytail: stateless pill for category filtering

import 'package:flutter/material.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/core/theme/theme_extension.dart';

class CategoryPill extends StatelessWidget {
  const CategoryPill({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });
  final IssueCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.fixTheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? theme.secondaryContainer : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? theme.systemBlue : theme.hairlineBorder,
            width: 0.5,
          ),
        ),
        child: Text(
          category.labelEn,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? theme.systemBlue : theme.darkBackground,
          ),
        ),
      ),
    );
  }
}
