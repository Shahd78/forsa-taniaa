
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final fb.FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthCubit({
    fb.FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  })  : _firebaseAuth = firebaseAuth ?? fb.FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        super(const AuthState());

  Future<void> checkAuthStatus() async {
    final currentUser = _firebaseAuth.currentUser;
    if (currentUser == null) {
      emit(state.copyWith(status: AuthStatus.unauthenticated));
      return;
    }
    await _loadUserProfile(currentUser.uid);
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;
      final uid = user!.uid;

      await user.updateDisplayName(name);
      await user.reload();

      final newUser = UserModel(
        uid: uid,
        name: name,
        email: email,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(uid).set(newUser.toMap());
      emit(state.copyWith(status: AuthStatus.authenticated, user: newUser));
    } on fb.FirebaseAuthException catch (e) {
      emit(state.copyWith(status: AuthStatus.error, errorMessage: _mapError(e)));
    } catch (_) {
      emit(state.copyWith(status: AuthStatus.error, errorMessage: 'An unexpected error occurred'));
    }
  }

  Future<void> login({required String email, required String password}) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _loadUserProfile(credential.user!.uid);
    } on fb.FirebaseAuthException catch (e) {
      emit(state.copyWith(status: AuthStatus.error, errorMessage: _mapError(e)));
    } catch (_) {
      emit(state.copyWith(status: AuthStatus.error, errorMessage: 'An unexpected error occurred'));
    }
  }

  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (_) {}
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  Future<void> _loadUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();

      if (doc.exists && doc.data() != null) {
        final user = UserModel.fromMap(doc.data()!, uid);
        emit(state.copyWith(status: AuthStatus.authenticated, user: user));
      } else {
        final currentUser = _firebaseAuth.currentUser;
        if (currentUser != null) {
          final fallbackUser = UserModel(
            uid: uid,
            name: currentUser.displayName ?? 'Second Chance user',
            email: currentUser.email ?? '',
            createdAt: DateTime.now(),
          );

          await _firestore.collection('users').doc(uid).set(fallbackUser.toMap());

          emit(state.copyWith(status: AuthStatus.authenticated, user: fallbackUser));
        } else {
          emit(state.copyWith(status: AuthStatus.unauthenticated));
        }
      }
    } catch (_) {
      emit(state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'Unable to load user data. Please check your internet connection.',
      ));
    }
  }

  String _mapError(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Account not found';
      case 'wrong-password':
        return 'Incorrect password';
      case 'email-already-in-use':
        return 'This email is already in use';
      case 'weak-password':
        return 'Password is too weak';
      case 'invalid-email':
        return 'Invalid email format';
      default:
        return 'Something went wrong, please try again';
    }
  }
}
