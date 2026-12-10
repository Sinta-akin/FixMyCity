// FixMyStreet — Language Toggle (EN / नेपाली)
// ponytail: stateless pill-style toggle matching the screenshot design

import 'package:flutter/material.dart';

class LanguageToggle extends StatelessWidget {
  const LanguageToggle({
    super.key,
    required this.currentLang,
    required this.onChanged,
  });
  final String currentLang;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Pill(
          label: 'EN',
          active: currentLang == 'en',
          onTap: () => onChanged('en'),
        ),
        const SizedBox(width: 8),
        _Pill(
          label: 'ने',
          active: currentLang == 'ne',
          onTap: () => onChanged('ne'),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF007AFF) : const Color(0xFFF2F2F7),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : const Color(0xFF6E6E73),
          ),
        ),
      ),
    );
  }
}
