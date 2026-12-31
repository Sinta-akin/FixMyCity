// FixMyStreet — Profile View
// ponytail: profile, points, badges, language, settings

import 'package:flutter/material.dart';
import 'package:fixmycity/viewmodels/profile_viewmodel.dart';
import 'package:fixmycity/core/di.dart';
import 'package:fixmycity/data/models/user_profile.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';
import 'package:fixmycity/widgets/language_toggle.dart';
import 'package:fixmycity/widgets/primary_button.dart';
import 'package:fixmycity/widgets/badge_item.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  late final ProfileViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = ProfileViewModel(
      AppDI.instance.authRepository,
      AppDI.instance.issueRepository,
    );
    _vm.addListener(() => setState(() {}));
    _vm.load();
  }

  @override
  void dispose() {
    _vm.removeListener(() => setState(() {}));
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF0D0D0F),
        title: Text(
          l10n.s('profile'),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.25,
          ),
        ),
      ),
      body: _vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              children: [
                // Header card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF137547),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        child: const Icon(Icons.person, size: 34, color: Colors.white),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _vm.displayName,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_vm.points} ${l10n.s('points')}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFE5F1FF),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Badges
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Text(
                        l10n.s('badges'),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 96,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: civicBadges.length,
                    itemBuilder: (_, i) => BadgeItem(
                      badge: civicBadges[i],
                      earned: _vm.badges.contains(civicBadges[i].id),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Settings
                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.translate, color: Color(0xFF007AFF)),
                        title: Text(l10n.s('language')),
                        trailing: LanguageToggle(
                          currentLang: _vm.language,
                          onChanged: (lang) => _vm.toggleLanguage(),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          _vm.isDarkMode
                              ? Icons.dark_mode
                              : Icons.light_mode,
                          color: const Color(0xFF007AFF),
                        ),
                        title: Text(
                          _vm.isDarkMode
                              ? l10n.s('dark_mode')
                              : l10n.s('light_mode'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF007AFF),
                          ),
                        ),
                        trailing: Switch(
                          value: _vm.isDarkMode,
                          onChanged: (_) => _vm.toggleDarkMode(),
                          activeTrackColor: const Color(0xFF007AFF),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.person_off, color: Color(0xFF007AFF)),
                        title: Text(
                          _vm.isOfficerMode
                              ? l10n.s('citizen_mode')
                              : l10n.s('switch_officer'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF007AFF),
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right, size: 18),
                        onTap: _vm.toggleOfficerMode,
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.sync, color: Color(0xFF007AFF)),
                        title: Text(
                          _vm.pendingSyncCount > 0
                              ? '${l10n.s('pending_sync')} (${_vm.pendingSyncCount})'
                              : l10n.s('pending_sync'),
                        ),
                        trailing: const Icon(Icons.chevron_right, size: 18),
                        onTap: () {},
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.restart_alt, color: Color(0xFFFF3B30)),
                        title: Text(
                          l10n.s('reset_demo'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFFF3B30),
                          ),
                        ),
                        onTap: () => _showResetConfirm(context, l10n),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  void _showResetConfirm(BuildContext context, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.s('reset_confirm_title')),
        content: Text(l10n.s('reset_confirm_body')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.s('cancel')),
          ),
          PrimaryButton(
            label: l10n.s('reset_demo'),
            onPressed: () async {
              Navigator.pop(context);
              await _vm.resetDemoData();
            },
            enabled: !_vm.isLoading,
            fullWidth: false,
          ),
        ],
      ),
    );
  }
}