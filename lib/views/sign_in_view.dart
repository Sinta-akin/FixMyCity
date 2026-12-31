// FixMyStreet — Sign-in view (Google + email link).
// Shown only when Firebase is configured and the user is signed out
// (see router guard). Demo builds never reach this screen.
// Honest failure handling: cancel = silent, errors = localized message,
// never a fake "signed in" state.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:fixmycity/core/di.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';
import 'package:fixmycity/core/theme/theme_extension.dart';
import 'package:fixmycity/data/repositories/firebase_auth_repository.dart';
import 'package:fixmycity/widgets/primary_button.dart';

class SignInView extends StatefulWidget {
  const SignInView({super.key});

  @override
  State<SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<SignInView> {
  final _emailController = TextEditingController();
  bool _busy = false;
  String? _message;
  bool _messageIsError = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _setBusy(bool v) {
    if (mounted) setState(() => _busy = v);
  }

  void _show(String key, {bool error = false}) {
    if (!mounted) return;
    setState(() {
      _message = AppLocalizations.of(context).s(key);
      _messageIsError = error;
    });
  }

  Future<void> _afterSignIn() async {
    // Flush any reports queued while signed out (offline → signed-in).
    try {
      await AppDI.instance.syncRepository.syncPending();
    } catch (_) {
      // Sync failures surface in My Reports; never block navigation.
    }
  }

  Future<void> _signInGoogle() async {
    if (_busy) return;
    _setBusy(true);
    try {
      await AppDI.instance.firebaseAuth.signInWithGoogle();
      await _afterSignIn();
      // Router guard redirects to '/' once auth state flips.
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        _show('sign_in_cancelled');
      } else {
        _show('sign_in_error', error: true);
      }
    } on FirebaseAuthException {
      _show('sign_in_error', error: true);
    } catch (_) {
      _show('sign_in_error', error: true);
    } finally {
      _setBusy(false);
    }
  }

  Future<void> _sendEmailLink() async {
    if (_busy) return;
    final email = _emailController.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      _show('sign_in_invalid_email', error: true);
      return;
    }
    _setBusy(true);
    try {
      await AppDI.instance.firebaseAuth.sendEmailLink(email);
      _show('sign_in_email_sent');
    } on FirebaseAuthException {
      _show('sign_in_error', error: true);
    } catch (_) {
      _show('sign_in_error', error: true);
    } finally {
      _setBusy(false);
    }
  }

  void _skip() {
    // Browsing without an account is allowed; sync stays queued until
    // sign-in (SyncRepository throws on signed-out upload by design).
    // Router guard re-reads state via refreshListenable only on auth
    // changes, so force a navigation nudge back home.
    AppDI.instance.markSkippedSignIn();
    if (mounted) {
      // ignore: use_build_context_synchronously
      GoRouter.of(context).go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.fixTheme;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: theme.lightBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
          children: [
            Icon(Icons.location_on_rounded, size: 72, color: theme.systemBlue),
            const SizedBox(height: 20),
            Text(
              l10n.s('sign_in_title'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: theme.darkSurface,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.s('sign_in_subtitle'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: theme.onSurfaceVariant),
            ),
            const SizedBox(height: 36),
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: _busy ? null : _signInGoogle,
                icon: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.account_circle_outlined),
                label: Text(l10n.s('sign_in_google')),
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.darkSurface,
                  side: BorderSide(color: theme.separator),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: Divider(color: theme.separator)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    l10n.s('sign_in_email_or'),
                    style: TextStyle(color: theme.labelSecondary),
                  ),
                ),
                Expanded(child: Divider(color: theme.separator)),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: InputDecoration(
                hintText: l10n.s('sign_in_email_hint'),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: theme.separator),
                ),
                filled: true,
                fillColor: theme.surfaceCard,
              ),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: l10n.s('sign_in_email_button'),
              onPressed: _sendEmailLink,
              enabled: !_busy,
            ),
            if (_message != null) ...[
              const SizedBox(height: 16),
              Text(
                _message!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _messageIsError ? theme.systemRed : theme.systemGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 24),
            TextButton(
              onPressed: _busy ? null : _skip,
              child: Text(l10n.s('sign_in_skip')),
            ),
          ],
        ),
      ),
    );
  }
}

/// Completes a pending email-link sign-in whose email wasn't stored
/// (cross-device). Returns true on success.
Future<bool> completeEmailLinkWithEmail(
  BuildContext context, {
  required FirebaseAuthRepository auth,
  required String email,
  required String link,
}) async {
  try {
    await auth.signInWithEmailLink(email: email, link: link);
    await AppDI.instance.syncRepository.syncPending();
    return true;
  } catch (_) {
    return false;
  }
}
