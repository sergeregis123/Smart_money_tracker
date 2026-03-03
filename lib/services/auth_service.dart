import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Callback for OTP sent successfully
  void Function(String)? _onOtpSent;
  // Callback for verification failed
  void Function(String)? _onVerificationFailed;
  // Callback for verification completed (auto-detect)
  void Function(UserCredential)? _onVerificationCompleted;

  /// Get the currently authenticated user
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  /// Check if user is authenticated
  bool isAuthenticated() {
    return _auth.currentUser != null;
  }

  /// Stream of auth state changes
  Stream<User?> get authStateChanges {
    return _auth.authStateChanges();
  }

  /// Send OTP to the provided phone number
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required void Function(String verificationId) onOtpSent,
    required void Function(String message) onVerificationFailed,
    required void Function(UserCredential) onVerificationCompleted,
  }) async {
    _onOtpSent = onOtpSent;
    _onVerificationFailed = onVerificationFailed;
    _onVerificationCompleted = onVerificationCompleted;

    debugPrint('verifyPhoneNumber called with: $phoneNumber');

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-retrieval or instant verification
          debugPrint('Auto verification completed');
          final userCredential = await _auth.signInWithCredential(credential);
          _onVerificationCompleted?.call(userCredential);
        },
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('Verification failed: ${e.message}');
          _onVerificationFailed?.call(_getErrorMessage(e.code));
        },
        codeSent: (String verificationId, int? resendToken) {
          debugPrint('OTP sent, verificationId: $verificationId');
          onOtpSent(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          debugPrint('Auto retrieval timeout for: $verificationId');
        },
        timeout: const Duration(seconds: 60),
        autoRetrievedSmsCodeForTesting: null,
      );
    } catch (e) {
      debugPrint('Error sending OTP: $e');
      onVerificationFailed('Failed to send OTP. Please try again.');
    }
  }

  /// Sign in with the OTP code
  Future<UserCredential?> signInWithOtp({
    required String verificationId,
    required String otpCode,
  }) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otpCode,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      debugPrint('Sign in successful: ${userCredential.user?.uid}');
      return userCredential;
    } on FirebaseAuthException catch (e) {
      debugPrint('Sign in failed: ${e.message}');
      throw Exception(_getErrorMessage(e.code));
    }
  }

  /// Sign out the current user
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      debugPrint('User signed out successfully');
    } catch (e) {
      debugPrint('Error signing out: $e');
      throw Exception('Failed to sign out');
    }
  }

  /// Get error message from Firebase Auth error code
  String _getErrorMessage(String code) {
    switch (code) {
      case 'invalid-phone-number':
        return 'Invalid phone number format';
      case 'quota-exceeded':
        return 'SMS quota exceeded. Please try again later';
      case 'user-disabled':
        return 'This user has been disabled';
      case 'invalid-verification-code':
        return 'Invalid OTP code';
      case 'session-expired':
        return 'Session expired. Please request a new OTP';
      case 'network-request-failed':
        return 'Network error. Please check your connection';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      default:
        return 'Authentication failed. Please try again';
    }
  }
}
