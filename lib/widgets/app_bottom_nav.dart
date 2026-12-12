// FixMyStreet — Bottom Navigation Bar
// ponytail: floating tab bar with frosted glass look

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.l10n,
    this.showOfficerTab = false,
    this.onOfficerTap,
  });
  final int currentIndex;
  final ValueChanged<int> onTap;
  final AppLocalizations? l10n;
  final bool showOfficerTab;
  final VoidCallback? onOfficerTap;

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
          height: 72,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.85),
            border: const Border(
              top: BorderSide(color: Color(0x0D000000), width: 0.5),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.explore_outlined,
                activeIcon: Icons.explore,
                label: l10n?.s('home') ?? 'Home',
                index: 0,
                currentIndex: currentIndex,
                onTap: onTap,
              ),
              _NavItem(
                icon: Icons.map_outlined,
                activeIcon: Icons.map,
                label: l10n?.s('map') ?? 'Map',
                index: 1,
                currentIndex: currentIndex,
                onTap: onTap,
              ),
              const SizedBox(width: 46), // FAB spacing
              _NavItem(
                icon: Icons.assignment_outlined,
                activeIcon: Icons.assignment,
                label: l10n?.s('my_reports_tab') ?? 'My Reports',
                index: 3,
                currentIndex: currentIndex,
                onTap: onTap,
              ),
              _NavItem(
                icon: Icons.person_outlined,
                activeIcon: Icons.person,
                label: l10n?.s('profile_tab') ?? 'Profile',
                index: 4,
                currentIndex: currentIndex,
                onTap: onTap,
              ),
              if (showOfficerTab)
                _NavItem(
                  icon: Icons.admin_panel_settings_outlined,
                  activeIcon: Icons.admin_panel_settings,
                  label: l10n?.s('officer_dashboard') ?? 'Officer',
                  index: 5,
                  currentIndex: -1,
                  onTap: (_) => onOfficerTap?.call(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.onTap,
  });
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int index;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final active = currentIndex == index;
    return GestureDetector(
      onTap: () => onTap(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            active ? activeIcon : icon,
            size: 22,
            color: active ? const Color(0xFF007AFF) : const Color(0xFF8E8E93),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: active ? const Color(0xFF007AFF) : const Color(0xFF8E8E93),
            ),
          ),
        ],
      ),
    );
  }
}
