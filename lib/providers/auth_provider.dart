import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../services/auth_service.dart';

// AuthService provider
final authServiceProvider = Provider<AuthService>((ref) => AuthService());

// AuthState - small immutable class
class AuthState {
  final bool isloading;
  final bool otpSent;
  final String? verificationId;
  final String? error;
  final User? user;
  final Map<String, dynamic>? profile; // user profile doc

  AuthState({
    this.isloading = false,
    this.otpSent = false,
    this.verificationId,
    this.error,
    this.user,
    this.profile,
  });

  AuthState copyWith({
    bool? isloading,
    bool? otpSent,
    String? verificationId,
    String? error,
    User? user,
    Map<String, dynamic>? profile,
  }) {
    return AuthState(
      isloading: isloading ?? this.isloading,
      otpSent: otpSent ?? this.otpSent,
      verificationId: verificationId ?? this.verificationId,
      error: error,
      user: user ?? this.user,
      profile: profile ?? this.profile,
    );
  }
}

// AuthNotifier
class AuthNotifier extends StateNotifier<AuthState> {
  final Ref ref;
  late final AuthService _service;
  late final Stream<User?> _authStream;
  AuthNotifier(this.ref) : super(AuthState()) {
    _service = ref.read(authServiceProvider);
    _authStream = _service.authStateChanges();
    _authStream.listen((user) async {
      if (user != null) {
        final profile = await _service.fetchUserProfile(user.uid);
        state = state.copyWith(user: user, profile: profile, error: null, isloading: false);
      } else {
        state = AuthState();
      }
    });
  }

  Future<void> sendOtp(String phone) async {
    state = state.copyWith(isloading: true, error: null);
    await _service.sendOtp(
      phone: phone,
      onCodeSent: (vid) {
        state = state.copyWith(isloading: false, otpSent: true, verificationId: vid);
      },
      onError: (err) {
        state = state.copyWith(isloading: false, error: err);
      },
    );
  }

  Future<bool> verifyOtp(String smsCode) async {
    if (state.verificationId == null) {
      state = state.copyWith(error: 'No verification id, resend OTP.');
      return false;
    }
    try {
      state = state.copyWith(isloading: true);
      final cred = await _service.verifyOtpAndSignIn(
        verificationId: state.verificationId!,
        smsCode: smsCode,
      );
      final user = cred.user;
      if (user != null) {
        // ensure user doc exists
        await _service.ensureUserDoc(uid: user.uid, phone: user.phoneNumber);
        final profile = await _service.fetchUserProfile(user.uid);
        state = state.copyWith(user: user, profile: profile, isloading: false, otpSent: false);
        return true;
      }
      state = state.copyWith(isloading: false, error: 'Sign in failed');
      return false;
    } catch (e) {
      state = state.copyWith(isloading: false, error: 'Invalid OTP or error: $e');
      return false;
    }
  }

  Future<void> updateProfile(String name) async {
    final u = state.user;
    if (u == null) return;
    await _service.updateUserProfile(u.uid, {'name': name});
    final profile = await _service.fetchUserProfile(u.uid);
    state = state.copyWith(profile: profile);
  }

  Future<void> signOut() async {
    await _service.signOut();
    state = AuthState();
  }
  
   Future<void> saveUser({
  required String name,
  required String mobile,
  }) async {
  final user = state.user;
  if (user == null) return;

  await _service.saveUserProfile(
    uid: user.uid,
    name: name,
    mobile: mobile,
  );

  final profile = await _service.fetchUserProfile(user.uid);
  state = state.copyWith(profile: profile);
}


}




final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) => AuthNotifier(ref));
