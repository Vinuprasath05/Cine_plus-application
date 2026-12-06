import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

class AuthController extends ChangeNotifier {
  final AuthService _service = AuthService();

  bool isLoading = false;
  String error = '';

  Future<bool> execute(Future<void> Function() action) async {
    isLoading = true;
    error = '';
    notifyListeners();

    try {
      await action();
      return true;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          error = 'Incorrect email or password.';
          break;

        case 'invalid-email':
          error = 'Please enter a valid email address.';
          break;

        case 'email-already-in-use':
          error = 'This email is already registered.';
          break;

        case 'weak-password':
          error = 'Password must be at least 6 characters.';
          break;

        case 'network-request-failed':
          error = 'Please check your internet connection.';
          break;

        case 'too-many-requests':
          error = 'Too many attempts. Please try again later.';
          break;

        default:
          error = 'Authentication failed. Please try again.';
      }
      return false;
    } catch (e) {
      error = 'Something went wrong. Please try again.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) {
    return execute(() => _service.login(email, password));
  }

  Future<bool> register(
      String name, String email, String password) {
    return execute(
      () => _service.register(name, email, password),
    );
  }

  Future<void> logout() => _service.logout();
}