// FixMyStreet — Category Pill (segmented filter)
// ponytail: stateless pill for category filtering

import 'package:flutter/material.dart';
import 'package:fixmycity/data/models/issue_report.dart';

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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE5F1FF) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF007AFF)
                : const Color(0x0D000000),
            width: 0.5,
          ),
        ),
        child: Text(
          category.labelEn,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected
                ? const Color(0xFF007AFF)
                : const Color(0xFF0D0D0F),
          ),
        ),
      ),
    );
  }
}
