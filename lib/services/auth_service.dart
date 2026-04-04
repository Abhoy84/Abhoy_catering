import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart' as gsis;
import 'package:google_sign_in_all_platforms/google_sign_in_all_platforms.dart' as gsapp;

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Web Client ID from Google Cloud Console
  static const String _clientId = '39101208413-5da9tarsm9kopq67bv665nhk9m06djcl.apps.googleusercontent.com';

  // Initialize GoogleSignIn for Mobile/Web
  final gsis.GoogleSignIn _googleSignIn = gsis.GoogleSignIn(
    clientId: kIsWeb ? _clientId : null,
    scopes: ['email', 'profile'],
  );

  // Initialize for all platforms (Windows support) - Nullable to avoid errors on Web
  late final gsapp.GoogleSignIn? _googleSignInAllPlatforms;

  AuthService() {
    // Only initialize desktop sign-in if we're not on web and are on a desktop platform
    if (!kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux)) {
      _googleSignInAllPlatforms = gsapp.GoogleSignIn(
        params: gsapp.GoogleSignInParams(
          clientId: _clientId,
          scopes: ['email', 'profile'],
          redirectPort: 3000,
        ),
      );
    } else {
      _googleSignInAllPlatforms = null;
    }
  }

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Check if user is signed in
  bool get isSignedIn => _auth.currentUser != null;

  // Get user info
  String? get userName => _auth.currentUser?.displayName;
  String? get userEmail => _auth.currentUser?.email;
  String? get userPhotoUrl => _auth.currentUser?.photoURL;

  // Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      String? idToken;
      String? accessToken;

      if (!kIsWeb && Platform.isWindows) {
        print('🪟 Signing in on Windows...');
        final result = await _googleSignInAllPlatforms!.signIn();
        if (result == null) {
          print('⚠️ Windows sign-in canceled or failed');
          return null;
        }
        idToken = result.idToken;
        accessToken = result.accessToken;
      } else {
        print('📱/🌐 Signing in on Mobile/Web...');
        final gsis.GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
        if (googleUser == null) {
          print('⚠️ Sign-in canceled by user');
          return null;
        }
        final gsis.GoogleSignInAuthentication googleAuth = await googleUser.authentication;
        idToken = googleAuth.idToken;
        accessToken = googleAuth.accessToken;
      }

      if (idToken == null && accessToken == null) {
        throw Exception('Could not obtain auth tokens from Google');
      }

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: accessToken,
        idToken: idToken,
      );

      // Sign in to Firebase with the Google credential
      final userCredential = await _auth.signInWithCredential(credential);
      print('✅ Signed in successfully: ${userCredential.user?.displayName}');
      return userCredential;
    } catch (e) {
      print('❌ Error signing in with Google: $e');
      if (e.toString().contains('unimplemented')) {
        print('💡 Tip: On Windows, make sure google_sign_in_all_platforms is correctly configured.');
      }
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      if (kIsWeb || !Platform.isWindows) {
        await _googleSignIn.signOut();
      } else {
        await _googleSignInAllPlatforms!.signOut();
      }
      print('✅ Signed out successfully');
    } catch (e) {
      print('❌ Error signing out: $e');
      rethrow;
    }
  }

  // Sign in anonymously (for testing)
  Future<UserCredential> signInAnonymously() async {
    try {
      final userCredential = await _auth.signInAnonymously();
      print('✅ Signed in anonymously');
      return userCredential;
    } catch (e) {
      print('❌ Error signing in anonymously: $e');
      rethrow;
    }
  }
}
