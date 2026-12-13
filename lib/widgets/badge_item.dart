// FixMyStreet — Badge Item widget
// ponytail: small circular badge with earned/locked state

import 'package:flutter/material.dart';
import 'package:fixmycity/data/models/user_profile.dart';
import 'package:fixmycity/core/theme/theme_extension.dart';

class BadgeItem extends StatelessWidget {
  const BadgeItem({super.key, required this.badge, required this.earned});
  final BadgeInfo badge;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final theme = context.fixTheme;
    return Container(
      width: 72,
      margin: const EdgeInsets.only(right: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: earned
                  ? badge.iconColor.withValues(alpha: 0.15)
                  : theme.surfaceContainerLow,
              shape: BoxShape.circle,
              border: Border.all(
                color: earned ? badge.iconColor : theme.surfaceContainerHigh,
                width: 1.5,
              ),
            ),
            child: Icon(
              badge.icon,
              size: 24,
              color: earned ? badge.iconColor : theme.systemGray,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            earned ? badge.labelEn : l10n('badge_locked'),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: earned ? theme.darkBackground : theme.systemGray,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  String l10n(String key) {
    const lockedNe = 'लक भएको';
    return lockedNe;
  }
}
