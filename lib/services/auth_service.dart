import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthResult {
  final bool success;
  final bool firebaseNotConfigured;
  final bool cancelled;
  final String? errorMessage;
  final User? user;

  const AuthResult({
    required this.success,
    this.firebaseNotConfigured = false,
    this.cancelled = false,
    this.errorMessage,
    this.user,
  });
}

/// Real Firebase Auth + Google Sign-In 7.2.0 service.
///
/// If `google-services.json` (Android) or Firebase options are not yet added,
/// [isFirebaseConfigured] safely evaluates to `false` so the app remains 100%
/// usable in Guest/local mode without crashing or faking authentication.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  bool _initialized = false;
  bool _firebaseReady = false;
  bool _googleInitialized = false;

  bool get isFirebaseConfigured => _firebaseReady;

  User? get currentUser =>
      _firebaseReady ? FirebaseAuth.instance.currentUser : null;

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    try {
      await Firebase.initializeApp();
      _firebaseReady = true;
    } catch (_) {
      // Firebase config (google-services.json) not supplied yet.
      _firebaseReady = false;
    }
  }

  Future<AuthResult> signInWithGoogle() async {
    await initialize();
    if (!_firebaseReady) {
      return const AuthResult(
        success: false,
        firebaseNotConfigured: true,
        errorMessage: 'Firebase is not configured yet. Add google-services.json to enable Google Sign-In.',
      );
    }

    try {
      if (!_googleInitialized) {
        await GoogleSignIn.instance.initialize();
        _googleInitialized = true;
      }

      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        return const AuthResult(
          success: false,
          errorMessage: 'Missing Google ID token. Verify your SHA-1 fingerprint and Web client ID in Firebase.',
        );
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCred = await FirebaseAuth.instance.signInWithCredential(credential);
      return AuthResult(success: true, user: userCred.user);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const AuthResult(success: false, cancelled: true);
      }
      return AuthResult(success: false, errorMessage: e.description ?? e.code.name);
    } catch (e) {
      return AuthResult(success: false, errorMessage: e.toString());
    }
  }

  Future<void> signOut() async {
    if (!_firebaseReady) return;
    try {
      if (_googleInitialized) {
        await GoogleSignIn.instance.signOut();
      }
      await FirebaseAuth.instance.signOut();
    } catch (_) {
      // Best-effort sign out.
    }
  }
}
