import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Authentication state model
class AuthState {
  final User? user;
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
  }) : isAuthenticated = user != null;

  const AuthState.initial()
      : user = null,
        isLoading = false,
        error = null,
        isAuthenticated = false;

  AuthState loading() {
    return AuthState(
      user: user,
      isLoading: true,
      error: null,
    );
  }

  AuthState authenticated(User authenticatedUser) {
    return AuthState(
      user: authenticatedUser,
      isLoading: false,
      error: null,
    );
  }

  AuthState errorState(String errorMessage) {
    return AuthState(
      user: user,
      isLoading: false,
      error: errorMessage,
    );
  }

  AuthState signedOut() {
    return const AuthState.initial();
  }

  String get displayName => user?.displayName ?? user?.email ?? 'User';

  String? get email => user?.email;
}

/// Authentication StateNotifier
class AuthNotifier extends StateNotifier<AuthState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  static const String _rememberMeKey = 'remember_me';

  AuthNotifier() : super(const AuthState.initial()) {
    _auth.authStateChanges().listen((User? user) {
      if (user != null) {
        state = state.authenticated(user);
      } else {
        state = state.signedOut();
      }
    });
  }

  /// Sign in with email and password
  Future<void> signInWithEmail({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      state = state.loading();

      final userCred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = userCred.user;
      if (user != null) {
        await _updateUserProfile(
          user: user,
          loginMethod: 'email',
          isNewUser: false,
        );

        if (rememberMe) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool(_rememberMeKey, true);
        }
        state = state.authenticated(user);
      } else {
        state = state.errorState('Sign in failed: No user returned');
      }
    } on FirebaseAuthException catch (e) {
      String errorMsg = 'Login failed';
      if (e.code == 'user-not-found') {
        errorMsg = 'No account found for that email.';
      } else if (e.code == 'wrong-password') {
        errorMsg = 'Wrong password.';
      } else if (e.code == 'invalid-email') {
        errorMsg = 'Invalid email.';
      } else if (e.code == 'user-disabled') {
        errorMsg = 'This account has been disabled.';
      } else if (e.code == 'too-many-requests') {
        errorMsg = 'Too many requests. Please try again later.';
      } else {
        errorMsg = e.message ?? 'Login failed';
      }
      state = state.errorState(errorMsg);
    } catch (e) {
      state = state.errorState('Login failed: $e');
    }
  }

  /// Sign in with Google
  Future<void> signInWithGoogle() async {
    try {
      state = state.loading();

      UserCredential userCred;

      if (kIsWeb) {
        final googleProvider = GoogleAuthProvider()
          ..addScope('email')
          ..addScope('profile');
        userCred = await _auth.signInWithPopup(googleProvider);
      } else {
        try {
          if (await _googleSignIn.isSignedIn()) {
            await _googleSignIn.disconnect();
          }
        } catch (_) {}

        GoogleSignInAccount? googleUser;
        try {
          googleUser = await _googleSignIn.signIn().timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw Exception('Google Sign-In timeout. Please check your internet connection.');
            },
          );
        } catch (e) {
          String errorMessage = 'Google sign-in failed';
          if (e.toString().contains('PlatformException')) {
            errorMessage = 'Unable to connect to Google. Please ensure you have Google Play Services installed and try again.';
          } else if (e.toString().contains('timeout')) {
            errorMessage = 'Google sign-in took too long. Please check your connection and try again.';
          } else if (e.toString().contains('USER_CANCELLED')) {
            state = state.signedOut();
            return;
          } else if (e.toString().contains('status: 12501')) {
            errorMessage = 'Google Play Services error. Please update Google Play Services and try again.';
          }

          state = state.errorState(errorMessage);
          return;
        }

        if (googleUser == null) {
          state = state.signedOut();
          return;
        }

        GoogleSignInAuthentication? googleAuth;
        try {
          googleAuth = await googleUser.authentication;
        } catch (e) {
          state = state.errorState('Failed to authenticate with Google. Please try again.');
          return;
        }

        if (googleAuth.accessToken == null) {
          state = state.errorState('Google sign-in failed: No access token. Please try again.');
          return;
        }

        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        userCred = await _auth.signInWithCredential(credential);
      }

      final user = userCred.user;
      if (user != null) {
        await _updateUserProfile(
          user: user,
          loginMethod: 'google',
          isNewUser: userCred.additionalUserInfo?.isNewUser ?? false,
        );

        state = state.authenticated(user);
      } else {
        state = state.errorState('Google sign-in failed: No user returned');
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Google sign-in failed';

      if (e.code == 'network-request-failed') {
        errorMessage = 'Network error. Please check your internet connection.';
      } else if (e.code == 'account-exists-with-different-credential') {
        errorMessage = 'An account already exists with this email using a different sign-in method.';
      } else if (e.code == 'invalid-credential') {
        errorMessage = 'Invalid credentials. Please try again.';
      } else if (e.code == 'operation-not-allowed') {
        errorMessage = 'Google sign-in is not enabled. Please contact support.';
      } else if (e.code == 'user-disabled') {
        errorMessage = 'This user account has been disabled.';
      }

      state = state.errorState(errorMessage);
    } catch (e) {
      state = state.errorState('Google sign-in failed: ${e.toString()}');
    }
  }

  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)])
        .join();
  }

  /// Returns the SHA256 hash of [rawNonce], base64url-encoded without padding.
  /// Apple expects this in the authorization request; Firebase expects the raw
  /// nonce and hashes it itself to verify the ID token.
  String _sha256Base64UrlNonce(String rawNonce) {
    final bytes = utf8.encode(rawNonce);
    final digest = sha256.convert(bytes);
    return base64Url.encode(digest.bytes).replaceAll('=', '');
  }

  /// Sign in with Apple
  Future<void> signInWithApple() async {
    try {
      state = state.loading();

      if (kIsWeb) {
        await _signInWithAppleWeb();
      } else if (Platform.isAndroid) {
        final appleProvider = OAuthProvider('apple.com')
          ..addScope('email')
          ..addScope('name');

        final userCred = await _auth.signInWithProvider(appleProvider);

        final user = userCred.user;
        if (user != null) {
          await _updateUserProfile(
            user: user,
            loginMethod: 'apple',
            isNewUser: userCred.additionalUserInfo?.isNewUser ?? false,
          );
          state = state.authenticated(user);
        } else {
          state = state.errorState('Apple sign-in failed: No user returned');
        }
      } else if (Platform.isIOS || Platform.isMacOS) {
        await _signInWithAppleNative();
      } else {
        state = state.errorState('Apple Sign-In not supported on this platform');
      }
    } catch (e) {
      if (e is FirebaseAuthException) {
        String errorMsg = 'Apple Sign-In failed';
        if (e.code == 'CANCELLED') {
          errorMsg = 'Sign-In cancelled';
        } else if (e.code == 'NETWORK_ERROR') {
          errorMsg = 'Network error. Please check your connection.';
        } else if (e.code == 'INVALID_PROVIDER_ID') {
          errorMsg = 'Apple Sign-In is not configured on your device';
        }
        state = state.errorState('${errorMsg}: ${e.message}');
      } else if (e.toString().contains('SIGN_IN_CANCELLED')) {
        state = state.signedOut();
      } else {
        state = state.errorState('Apple Sign-In failed: $e');
      }
    }
  }

  /// Web Apple Sign-In using Firebase popup
  Future<void> _signInWithAppleWeb() async {
    try {
      final appleProvider = OAuthProvider('apple.com')
        ..addScope('email')
        ..addScope('name');

      final userCred = await _auth.signInWithPopup(appleProvider);

      final user = userCred.user;
      if (user != null) {
        await _updateUserProfile(
          user: user,
          loginMethod: 'apple',
          isNewUser: userCred.additionalUserInfo?.isNewUser ?? false,
        );
        state = state.authenticated(user);
      } else {
        state = state.errorState('Apple sign-in failed: No user returned');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Native iOS/macOS Apple Sign-In
  Future<void> _signInWithAppleNative() async {
    try {
      final rawNonce = _generateNonce();
      final hashedNonce = _sha256Base64UrlNonce(rawNonce);

      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
      );

      if (credential.identityToken == null) {
        state = state.errorState('Apple Sign-In failed: No identity token received. This might happen on non-first sign-ins. Try signing out and signing back in.');
        return;
      }

      final oauthCredential = OAuthProvider("apple.com").credential(
        idToken: credential.identityToken!,
        rawNonce: rawNonce,
        accessToken: credential.authorizationCode,
      );

      final userCred = await _auth.signInWithCredential(oauthCredential);

      final user = userCred.user;
      if (user != null) {
        await _updateUserProfile(
          user: user,
          loginMethod: 'apple',
          isNewUser: userCred.additionalUserInfo?.isNewUser ?? false,
        );
        state = state.authenticated(user);
      } else {
        state = state.errorState('Apple sign-in failed: No user returned');
      }
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        state = state.signedOut();
      } else {
        state = state.errorState('Apple Sign-In failed: ${e.message}');
        rethrow;
      }
    } on FirebaseAuthException catch (e) {
      String errorMsg = 'Apple Sign-In failed';
      if (e.code == 'invalid-credential') {
        errorMsg = 'Invalid credentials from Apple. Please try again or sign out and sign back in.';
      } else if (e.code == 'invalid-provider-id') {
        errorMsg = 'Apple Sign-In provider not configured. Check iOS app settings.';
      }

      state = state.errorState(errorMsg);
      rethrow;
    } catch (e) {
      state = state.errorState('Apple Sign-In error: $e');
      rethrow;
    }
  }

  /// Create user with email and password
  Future<void> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
    String? phoneNumber,
  }) async {
    try {
      state = state.loading();

      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (displayName != null && displayName.isNotEmpty) {
        await cred.user?.updateDisplayName(displayName);
        await cred.user?.reload();
      }

      final user = _auth.currentUser;
      if (user != null) {
        await _updateUserProfile(
          user: user,
          loginMethod: 'email',
          isNewUser: true,
          phoneNumber: phoneNumber,
        );

        state = state.authenticated(user);
      } else {
        state = state.errorState('Sign up failed: No user returned');
      }
    } on FirebaseAuthException catch (e) {
      String errorMsg = e.message ?? 'Sign up failed';
      if (e.code == 'email-already-in-use') {
        errorMsg = 'An account already exists for that email.';
      } else if (e.code == 'weak-password') {
        errorMsg = 'The password provided is too weak.';
      } else if (e.code == 'invalid-email') {
        errorMsg = 'Invalid email address.';
      }
      state = state.errorState(errorMsg);
    } catch (e) {
      state = state.errorState('Sign up failed: $e');
    }
  }

  /// Sign out from Firebase and Google (if applicable)
  Future<void> signOut() async {
    try {
      state = state.loading();

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_rememberMeKey);

      await _auth.signOut();

      if (!kIsWeb) {
        try {
          await _googleSignIn.disconnect();
        } catch (_) {}
        await _googleSignIn.signOut();
      }

      state = state.signedOut();
    } catch (e) {
      state = state.errorState('Sign out failed: $e');
    }
  }

  /// Permanently delete user account and associated data
  Future<void> deleteAccount() async {
    try {
      state = state.loading();
      final user = _auth.currentUser;

      if (user != null) {
        await _firestore.collection('users').doc(user.uid).delete();

        final tokensQuery = await _firestore
            .collection('user_tokens')
            .where('userId', isEqualTo: user.uid)
            .get();

        for (final doc in tokensQuery.docs) {
          await doc.reference.delete();
        }

        await user.delete();
        await signOut();
      } else {
        state = state.errorState('No user logged in to delete');
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        state = state.errorState(
            'For security, please log out and log in again to delete your account.');
      } else {
        state = state.errorState('Account deletion failed: ${e.message}');
      }
    } catch (e) {
      state = state.errorState('Account deletion failed: $e');
    }
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      state = state.loading();
      await _auth.sendPasswordResetEmail(email: email.trim());
      state = AuthState(
        user: state.user,
        isLoading: false,
        error: null,
      );
    } catch (e) {
      state = state.errorState('Password reset failed: $e');
    }
  }

  String _deriveDisplayName(User user, String loginMethod) {
    if (user.displayName != null && user.displayName!.isNotEmpty) {
      return user.displayName!;
    }

    final email = user.email ?? '';
    if (loginMethod == 'apple') {
      if (email.contains('privaterelay.appleid.com') || email.isEmpty) {
        return 'Apple User';
      }
      final localPart = email.split('@')[0];
      if (RegExp(r'^[a-z0-9]{8,}$').hasMatch(localPart)) {
        return 'Apple User';
      }
      return localPart;
    }

    if (email.isNotEmpty) {
      return email.split('@')[0];
    }

    return 'User';
  }

  /// Create or update user profile in Firestore
  Future<void> _updateUserProfile({
    required User user,
    required String loginMethod,
    required bool isNewUser,
    String? phoneNumber,
  }) async {
    try {
      final userRef = _firestore.collection('users').doc(user.uid);
      final docSnapshot = await userRef.get();

      final now = Timestamp.now();
      final derivedName = _deriveDisplayName(user, loginMethod);

      if (!docSnapshot.exists || isNewUser) {
        await userRef.set({
          'uid': user.uid,
          'email': user.email ?? '',
          'displayName': derivedName,
          'phoneNumber': phoneNumber ?? '',
          'photoURL': user.photoURL,
          'createdAt': now,
          'lastLoginAt': now,
          'loginMethod': loginMethod,
          'totalBookings': 0,
        });

        if ((user.displayName == null || user.displayName!.isEmpty) && derivedName != 'User') {
          try {
            await user.updateDisplayName(derivedName);
            await user.reload();
          } catch (_) {}
        }
      } else {
        final existingName = docSnapshot.data()?['displayName'] as String? ?? '';
        final shouldKeepExisting = existingName.isNotEmpty &&
            existingName != 'User' &&
            existingName != 'Apple User' &&
            (user.displayName == null || user.displayName!.isEmpty);

        final nameToUse = shouldKeepExisting ? existingName : derivedName;

        await userRef.update({
          'lastLoginAt': now,
          'email': user.email ?? docSnapshot.data()?['email'] ?? '',
          'displayName': nameToUse,
          'photoURL': user.photoURL ?? docSnapshot.data()?['photoURL'],
          if (phoneNumber != null && phoneNumber.isNotEmpty)
            'phoneNumber': phoneNumber,
        });
      }
    } catch (_) {}
  }

  /// Clear error state
  void clearError() {
    state = AuthState(
      user: state.user,
      isLoading: state.isLoading,
      error: null,
    );
  }

  /// Check if Remember Me is enabled
  Future<bool> isRememberMeEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_rememberMeKey) ?? false;
  }
}

/// Auth provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

/// Current user provider
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authProvider);
  return authState.user;
});

/// Auth state stream provider
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});
