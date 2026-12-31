// FixMyStreet — Language Toggle (EN / ने)
// ponytail: stateless toggle, caller handles state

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
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0x0D000000), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Pill(
            label: 'EN',
            active: currentLang == 'en',
            onTap: () => onChanged('en'),
          ),
          const SizedBox(width: 6),
          _Pill(
            label: 'ने',
            active: currentLang == 'ne',
            onTap: () => onChanged('ne'),
          ),
        ],
      ),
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFE5F1FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: active ? const Color(0xFF007AFF) : const Color(0xFF6E6E73),
          ),
        ),
      ),
    );
  }
}
