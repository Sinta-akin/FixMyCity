// FixMyStreet — Ward Selector Pill
// ponytail: displays current ward, opens selection (demo: read-only)

import 'package:flutter/material.dart';
import 'package:fixmycity/data/models/ward.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';
import 'package:fixmycity/core/theme/theme_extension.dart';

class WardSelectorPill extends StatelessWidget {
  const WardSelectorPill({super.key, required this.ward});
  final Ward? ward;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.fixTheme;
    final w = ward;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.hairlineBorder, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.location_city, size: 16, color: theme.systemBlue),
          const SizedBox(width: 6),
          Text(
            w != null ? 'वडा नं. ${w.wardNumber}' : l10n.s('ward'),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: theme.darkBackground,
            ),
          ),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right, size: 16, color: theme.systemGray),
        ],
      ),
    );
  }
}
