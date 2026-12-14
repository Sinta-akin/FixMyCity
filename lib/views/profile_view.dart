// FixMyStreet — Profile View
// ponytail: profile, points, badges, language, settings

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fixmycity/core/theme/theme_extension.dart';
import 'package:fixmycity/viewmodels/profile_viewmodel.dart';
import 'package:fixmycity/core/di.dart';
import 'package:fixmycity/data/models/user_profile.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';
import 'package:fixmycity/widgets/language_toggle.dart';
import 'package:fixmycity/widgets/primary_button.dart';
import 'package:fixmycity/widgets/badge_item.dart';
import 'package:fixmycity/core/config.dart';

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
    final theme = context.fixTheme;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: theme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: theme.darkBackground,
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
                    color: theme.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        child: const Icon(
                          Icons.person,
                          size: 34,
                          color: Colors.white,
                        ),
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
                              '${_vm.localeFormat.number(_vm.points)} ${l10n.s('points')}',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: theme.selectedFill,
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
                        leading: Icon(Icons.translate, color: theme.systemBlue),
                        title: Text(l10n.s('language')),
                        trailing: LanguageToggle(
                          currentLang: _vm.language,
                          onChanged: (lang) => _vm.toggleLanguage(),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          _vm.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                          color: theme.systemBlue,
                        ),
                        title: Text(
                          _vm.isDarkMode
                              ? l10n.s('dark_mode')
                              : l10n.s('light_mode'),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: theme.systemBlue,
                          ),
                        ),
                        trailing: Switch(
                          value: _vm.isDarkMode,
                          onChanged: (_) => _vm.toggleDarkMode(),
                          activeTrackColor: theme.systemBlue,
                        ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile.adaptive(
                        secondary: const Icon(Icons.translate),
                        title: Text(l10n.s('nepali_numerals')),
                        value: _vm.useNepaliNumerals,
                        onChanged: _vm.setNepaliNumerals,
                      ),
                      SwitchListTile.adaptive(
                        secondary: const Icon(Icons.calendar_month),
                        title: Text(l10n.s('bs_dates')),
                        value: _vm.useBsDates,
                        onChanged: _vm.setBsDates,
                      ),
                      SwitchListTile.adaptive(
                        secondary: const Icon(Icons.lock_outline),
                        title: Text(l10n.s('flag_secure')),
                        value: _vm.flagSecure,
                        onChanged: _vm.setFlagSecure,
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.privacy_tip_outlined),
                        title: Text(l10n.s('privacy_policy')),
                        trailing: const Icon(Icons.chevron_right, size: 18),
                        onTap: () => _showPrivacy(context, l10n),
                      ),
                      ListTile(
                        leading: const Icon(Icons.download_outlined),
                        title: Text(l10n.s('data_export')),
                        trailing: const Icon(Icons.chevron_right, size: 18),
                        onTap: () => _exportData(context, l10n),
                      ),
                      ListTile(
                        leading: Icon(
                          Icons.delete_forever_outlined,
                          color: theme.systemRed,
                        ),
                        title: Text(
                          l10n.s('delete_account'),
                          style: TextStyle(color: theme.systemRed),
                        ),
                        onTap: () => _confirmDelete(context, l10n),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.admin_panel_settings_outlined,
                          color: theme.systemBlue,
                        ),
                        title: Text(
                          _vm.isOfficerMode
                              ? l10n.s('role_officer')
                              : l10n.s('role_citizen'),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: theme.systemBlue,
                          ),
                        ),
                        subtitle: _vm.isOfficerMode
                            ? null
                            : Text(l10n.s('officer_only')),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(Icons.sync, color: theme.systemBlue),
                        title: Text(
                          _vm.pendingSyncCount > 0
                              ? '${l10n.s('pending_sync')} (${_vm.pendingSyncCount})'
                              : l10n.s('pending_sync'),
                        ),
                        trailing: const Icon(Icons.chevron_right, size: 18),
                        onTap: () {},
                      ),
                      if (!isDemoMode) ...[
                        const Divider(height: 1),
                        ListTile(
                          leading: Icon(
                            Icons.logout_outlined,
                            color: theme.systemRed,
                          ),
                          title: Text(
                            l10n.s('sign_out'),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: theme.systemRed,
                            ),
                          ),
                          onTap: () => _signOut(context, l10n),
                        ),
                      ],
                      if (isDemoMode) ...[
                        const Divider(height: 1),
                        ListTile(
                          leading: Icon(
                            Icons.restart_alt,
                            color: theme.systemRed,
                          ),
                          title: Text(
                            l10n.s('reset_demo'),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: theme.systemRed,
                            ),
                          ),
                          onTap: () => _showResetConfirm(context, l10n),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _signOut(BuildContext context, AppLocalizations l10n) async {
    await AppDI.instance.firebaseAuth.signOut();
    // Reset skip flag so the router guard returns to /sign-in.
    AppDI.instance.skipSignInThisSession = false;
    if (!context.mounted) return;
    // ignore: use_build_context_synchronously
    GoRouter.of(context).go('/sign-in');
  }

  void _showPrivacy(BuildContext context, AppLocalizations l10n) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.s('privacy_policy')),
        content: const SingleChildScrollView(
          child: Text(
            'FixMyCity collects only: report photos, confirmed GPS '
            '(while reporting), category, description, and optional voice note. '
            'Location is never collected in background. EXIF device metadata '
            'is stripped before upload. Data retained per docs/SECURITY.md. '
            'Full policy URL configured in Play Console / Remote Config.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.s('close')),
          ),
        ],
      ),
    );
  }

  Future<void> _exportData(BuildContext context, AppLocalizations l10n) async {
    final jsonStr = _vm.profile.toMap().toString();
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.s('data_export')),
        content: SingleChildScrollView(child: SelectableText(jsonStr)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.s('close')),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, AppLocalizations l10n) {
    final theme = context.fixTheme;
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.s('delete_account')),
        content: Text(l10n.s('delete_account_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.s('cancel')),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              // Prod: Cloud Function deletes auth + Firestore + Storage.
              // Local: clear prefs (demo reset re-seeds).
              await _vm.resetDemoData();
            },
            child: Text(
              l10n.s('delete'),
              style: TextStyle(color: theme.systemRed),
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
