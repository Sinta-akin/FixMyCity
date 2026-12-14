// FixMyStreet — Firebase Auth repository.
// Google Sign-In (google_sign_in v7 native API) + email-link (passwordless).
// Profile doc `users/{uid}` is created on first sign-in with points=0 and
// badges=[] (firestore.rules require exactly those zero defaults).
// Role (citizen/officer) comes ONLY from the server custom claim set by the
// `setUserRole` Cloud Function — never from client-writable fields.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:fixmycity/core/security/token_store.dart';

/// Thrown when email-link sign-in needs the email used to request the link
/// (link opened on a device/browser where it wasn't stored — e.g. new phone).
class EmailLinkNeedsEmailException implements Exception {
  const EmailLinkNeedsEmailException();
  @override
  String toString() => 'EmailLinkNeedsEmailException';
}

class FirebaseAuthRepository {
  FirebaseAuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
    TokenStore? tokenStore,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance,
       _google = googleSignIn ?? GoogleSignIn.instance,
       _tokenStore = tokenStore;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _google;
  final TokenStore? _tokenStore;

  static const _emailLinkKey = 'email_link_pending_v1';

  /// Deep-link base for email-link completion. `linkDomain` must be a
  /// Firebase-registered custom domain (NOT a default *.web.app /
  /// *.firebaseapp.com domain) and whitelisted in Auth → Settings →
  /// Authorized domains. Empty until a domain is registered (see
  /// docs/SETUP.md). Falls back to the project web URL
  /// `https://fixmycity-57717.firebaseapp.com/finishSignUp`, which works
  /// for email links only while the domain whitelist allows it.
  static const emailLinkUrl =
      'https://fixmycity-57717.firebaseapp.com/finishSignUp';

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  bool get isSignedIn => _auth.currentUser != null;

  /// Google Sign-In → Firebase credential. Returns the signed-in user.
  /// Throws [GoogleSignInException] on cancel/error (v7 API — callers
  /// treat `GoogleSignInExceptionCode.canceled` as a silent no-op).
  Future<User?> signInWithGoogle() async {
    final account = await _google.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw StateError('Google Sign-In returned no ID token');
    }
    final credential = GoogleAuthProvider.credential(idToken: idToken);
    final cred = await _auth.signInWithCredential(credential);
    await _ensureProfileDoc(cred.user);
    return cred.user;
  }

  /// Send a passwordless sign-in link to [email].
  /// Persists the email so the return link can complete sign-in without
  /// asking again (same-device flow).
  Future<void> sendEmailLink(String email) async {
    final acs = ActionCodeSettings(
      url: emailLinkUrl,
      handleCodeInApp: true,
      iOSBundleId: 'com.fixmystreet.fixmystreet',
      androidPackageName: 'com.fixmystreet.fixmystreet',
      androidInstallApp: true,
      androidMinimumVersion: '12',
    );
    await _auth.sendSignInLinkToEmail(email: email, actionCodeSettings: acs);
    await _tokenStore?.write(_emailLinkKey, email.trim());
  }

  bool isEmailSignInLink(String link) => _auth.isSignInWithEmailLink(link);

  /// Complete email-link sign-in. [link] is the full URI the app was opened
  /// with. Throws [EmailLinkNeedsEmailException] when the pending email is
  /// unknown (cross-device) — caller must ask for it and retry via
  /// [signInWithEmailLink].
  Future<User?> completeEmailLink(String link) async {
    if (!_auth.isSignInWithEmailLink(link)) return null;
    final email = await _tokenStore?.read(_emailLinkKey);
    if (email == null || email.isEmpty) {
      throw const EmailLinkNeedsEmailException();
    }
    return signInWithEmailLink(email: email, link: link);
  }

  Future<User?> signInWithEmailLink({
    required String email,
    required String link,
  }) async {
    final cred = await _auth.signInWithEmailLink(
      email: email.trim(),
      emailLink: link,
    );
    await _tokenStore?.delete(_emailLinkKey);
    await _ensureProfileDoc(cred.user);
    return cred.user;
  }

  Future<void> signOut() async {
    try {
      await _google.signOut();
    } catch (_) {
      // Google session cleanup must never block Firebase sign-out.
    }
    await _auth.signOut();
  }

  /// Create `users/{uid}` on first sign-in. Rules: create requires
  /// points==0 and badges empty. Uses set(merge:false→create) guarded by
  /// exists check so returning users keep server-written points/badges.
  Future<void> _ensureProfileDoc(User? user) async {
    if (user == null) return;
    final ref = _firestore.collection('users').doc(user.uid);
    final snap = await ref.get();
    if (snap.exists) return;
    await ref.set({
      'displayName': user.displayName ?? '',
      'language': 'en',
      'points': 0,
      'badges': <String>[],
      'useNepaliNumerals': false,
      'useBsDates': false,
      'flagSecure': false,
      'isDarkMode': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Server role from custom claims (set by `setUserRole` function).
  /// Returns 'citizen' when no claim present.
  Future<String> userRole(User user) async {
    final claims = (await user.getIdTokenResult()).claims;
    final role = claims?['role'] as String? ?? 'citizen';
    return (role == 'officer') ? 'officer' : 'citizen';
  }
}
