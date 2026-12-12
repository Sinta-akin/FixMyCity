// FixMyStreet — Badge Item widget
// ponytail: small circular badge with earned/locked state

import 'package:flutter/material.dart';
import 'package:fixmycity/data/models/user_profile.dart';

class BadgeItem extends StatelessWidget {
  const BadgeItem({super.key, required this.badge, required this.earned});
  final BadgeInfo badge;
  final bool earned;

  @override
  Widget build(BuildContext context) {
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
                  : const Color(0xFFF2F2F7),
              shape: BoxShape.circle,
              border: Border.all(
                color: earned ? badge.iconColor : const Color(0xFFE5E5EA),
                width: 1.5,
              ),
            ),
            child: Icon(
              badge.icon,
              size: 24,
              color: earned ? badge.iconColor : const Color(0xFF8E8E93),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            earned ? badge.labelEn : l10n('badge_locked'),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: earned ? const Color(0xFF0D0D0F) : const Color(0xFF8E8E93),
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
