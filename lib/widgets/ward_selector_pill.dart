// FixMyStreet — Ward Selector Pill
// ponytail: displays current ward, opens selection (demo: read-only)

import 'package:flutter/material.dart';
import 'package:fixmycity/data/models/ward_info.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';

class WardSelectorPill extends StatelessWidget {
  const WardSelectorPill({super.key, required this.ward});
  final Ward? ward;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final w = ward;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0x0D000000), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.location_city, size: 16, color: Color(0xFF007AFF)),
          const SizedBox(width: 6),
          Text(
            w != null ? 'वडा नं. ${w.wardNumber}' : l10n.s('ward'),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0D0D0F),
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, size: 16, color: Color(0xFF8E8E93)),
        ],
      ),
    );
  }
}
