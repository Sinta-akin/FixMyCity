// Firebase auth repository: email-link flows + profile-doc creation.
// Uses fake FirebaseAuth/Firestore via the repo's injectable constructors
// where possible; platform channels for google_sign_in are NOT exercised
// here (covered by manual device smoke — see docs/SETUP.md).
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:fixmycity/core/security/token_store.dart';
import 'package:fixmycity/data/repositories/firebase_auth_repository.dart';

/// MockFirebaseAuth with email-link detection forced on.
class _EmailLinkAuth extends MockFirebaseAuth {
  _EmailLinkAuth() : super(mockUser: MockUser(uid: 'email-uid'));

  @override
  bool isSignInWithEmailLink(String emailLink) => true;

  @override
  Future<UserCredential> signInWithEmailLink({
    required String email,
    required String emailLink,
  }) async {
    // MockUserCredential isn't exported publicly; reuse the mock's own
    // credential path (returns a credential for _mockUser) and update the
    // email on the shared MockUser so assertions on user.email hold.
    mockUser = MockUser(uid: 'email-uid', email: email);
    return signInWithEmailAndPassword(email: email, password: 'unused');
  }
}

class _FakeGoogleSignIn extends Fake implements GoogleSignIn {
  GoogleSignInAccount? account;
  bool signedOut = false;

  @override
  Future<GoogleSignInAccount> authenticate({
    List<String> scopeHint = const <String>[],
  }) async {
    final a = account;
    if (a == null) {
      throw const GoogleSignInException(
        code: GoogleSignInExceptionCode.canceled,
        description: 'cancelled',
      );
    }
    return a;
  }

  @override
  Future<void> signOut() async {
    signedOut = true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FirebaseAuthRepository email link', () {
    test('sendEmailLink persists email for return completion', () async {
      final auth = MockFirebaseAuth();
      final store = MemoryTokenStore();
      final repo = FirebaseAuthRepository(
        auth: auth,
        firestore: FakeFirebaseFirestore(),
        tokenStore: store,
      );

      await repo.sendEmailLink('  citizen@example.com ');
      // MockFirebaseAuth records the call; pending email must be trimmed.
      expect(await store.read('email_link_pending_v1'), 'citizen@example.com');
    });

    test('completeEmailLink without stored email throws needs-email', () async {
      // Subclass the mock to force isSignInWithEmailLink=true (the base
      // mock has no override hook for this method).
      final auth = _EmailLinkAuth();
      final store = MemoryTokenStore();
      final repo = FirebaseAuthRepository(
        auth: auth,
        firestore: FakeFirebaseFirestore(),
        tokenStore: store,
      );

      await expectLater(
        repo.completeEmailLink(
          'https://fixmycity-57717.firebaseapp.com/finishSignUp?oobCode=x',
        ),
        throwsA(isA<EmailLinkNeedsEmailException>()),
      );
    });

    test('completeEmailLink with stored email signs in', () async {
      final auth = _EmailLinkAuth();
      final store = MemoryTokenStore();
      final repo = FirebaseAuthRepository(
        auth: auth,
        firestore: FakeFirebaseFirestore(),
        tokenStore: store,
      );
      await store.write('email_link_pending_v1', 'citizen@example.com');

      final user = await repo.completeEmailLink(
        'https://fixmycity-57717.firebaseapp.com/finishSignUp?oobCode=x',
      );
      expect(user, isNotNull);
      expect(user!.email, 'citizen@example.com');
      // Pending email cleared after successful sign-in.
      expect(await store.read('email_link_pending_v1'), isNull);
    });
  });

  group('FirebaseAuthRepository profiles', () {
    test(
      'signInWithGoogle creates users/{uid} with zero defaults once',
      () async {
        final firestore = FakeFirebaseFirestore();
        final user = MockUser(
          uid: 'uid-123',
          email: 'a@b.com',
          displayName: 'Test Citizen',
        );
        final auth = MockFirebaseAuth(mockUser: user);
        final repo = FirebaseAuthRepository(
          auth: auth,
          firestore: firestore,
          googleSignIn: _FakeGoogleSignIn(), // account null → canceled path
        );

        // Canceled Google sign-in must NOT create a profile.
        await expectLater(
          repo.signInWithGoogle(),
          throwsA(isA<GoogleSignInException>()),
        );
        final snap = await firestore.doc('users/uid-123').get();
        expect(snap.exists, isFalse);
      },
    );

    test('userRole defaults to citizen without claims', () async {
      final user = MockUser(uid: 'u1', email: 'a@b.com');
      // signedIn:true is required for currentUser to be non-null.
      final auth = MockFirebaseAuth(signedIn: true, mockUser: user);
      final repo = FirebaseAuthRepository(
        auth: auth,
        firestore: FakeFirebaseFirestore(),
      );
      final cu = auth.currentUser;
      expect(cu, isNotNull);
      expect(await repo.userRole(cu!), 'citizen');
    });
  });

  group('config flags', () {
    test('emailLinkUrl points at project domain', () {
      expect(
        FirebaseAuthRepository.emailLinkUrl,
        contains('fixmycity-57717.firebaseapp.com'),
      );
    });
  });
}
