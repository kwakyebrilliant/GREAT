import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;
  String? _username;
  String? _errorMessage;
  User? _firebaseUser;
  Map<String, dynamic>? _userData;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool get isAuthenticated => _isAuthenticated;
  String? get username => _username;
  String? get errorMessage => _errorMessage;
  User? get firebaseUser => _firebaseUser;
  Map<String, dynamic>? get userData => _userData;

  AuthProvider() {
    _checkAuthStatus();
    // Listen to auth state changes
    _auth.authStateChanges().listen((User? user) {
      if (user != null) {
        _firebaseUser = user;
        _loadUserDataFromFirestore(user.uid);
      } else {
        // Only clear if we're sure there's no session being restored
        // Don't clear immediately on web refresh - wait a bit
        Future.delayed(const Duration(milliseconds: 500), () {
          if (_auth.currentUser == null) {
            _firebaseUser = null;
            _isAuthenticated = false;
            _username = null;
            _userData = null;
            notifyListeners();
          }
        });
      }
    });
  }

  Future<void> _checkAuthStatus() async {
    // Wait a bit for Firebase Auth to restore session on web
    if (kIsWeb) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }

    final user = _auth.currentUser;
    if (user != null) {
      _firebaseUser = user;
      await _loadUserDataFromFirestore(user.uid);
    } else {
      // Check SharedPreferences as fallback
      final prefs = await SharedPreferences.getInstance();
      final savedAuth = prefs.getBool('isAuthenticated') ?? false;
      final savedUsername = prefs.getString('username');

      if (savedAuth && savedUsername != null) {
        // User was authenticated, but Firebase session might be restoring
        // Keep the saved state temporarily
        _isAuthenticated = true;
        _username = savedUsername;
        notifyListeners();

        // Wait a bit more and check again
        if (kIsWeb) {
          Future<void>.delayed(const Duration(milliseconds: 1000), () async {
            final currentUser = _auth.currentUser;
            if (currentUser != null && currentUser.uid.isNotEmpty) {
              await _loadUserDataFromFirestore(currentUser.uid);
            }
          });
        }
      } else {
        _isAuthenticated = false;
        _username = null;
        notifyListeners();
      }
    }
  }

  Future<void> _loadUserDataFromFirestore(String uid) async {
    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();

      if (userDoc.exists) {
        _userData = userDoc.data();
        _username = (_userData?['username'] as String?) ??
            (_userData?['name'] as String?) ??
            ((_userData?['email'] as String?)?.split('@')[0]) ??
            _firebaseUser?.email?.split('@')[0];
        _isAuthenticated = true;

        // Save auth status
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isAuthenticated', true);
        if (_username != null) {
          await prefs.setString('username', _username!);
        }

        notifyListeners();
      } else {
        // User document doesn't exist in users collection
        _errorMessage = 'User not found in system';
        await logout();
      }
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        _errorMessage =
            'Permission denied. Please check Firestore security rules.';
      } else {
        _errorMessage = 'Firestore error: ${e.message ?? e.code}';
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading user data: ${e.toString()}';
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _errorMessage = null;
    notifyListeners();

    try {
      // Sign in with Firebase Auth
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (userCredential.user != null) {
        // Check if user exists in users collection
        try {
          final userDoc = await _firestore
              .collection('users')
              .doc(userCredential.user!.uid)
              .get();

          if (userDoc.exists) {
            // Load user data from Firestore
            await _loadUserDataFromFirestore(userCredential.user!.uid);
            return true;
          } else {
            // User authenticated but not in users collection
            await _auth.signOut();
            _errorMessage =
                'User not found in system. Please contact administrator.';
            notifyListeners();
            return false;
          }
        } on FirebaseException catch (e) {
          await _auth.signOut();
          if (e.code == 'permission-denied') {
            _errorMessage =
                'Permission denied. Please check Firestore security rules.';
          } else {
            _errorMessage = 'Firestore error: ${e.message ?? e.code}';
          }
          notifyListeners();
          return false;
        }
      } else {
        _errorMessage = 'Authentication failed';
        notifyListeners();
        return false;
      }
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          _errorMessage = 'No user found with this email';
          break;
        case 'wrong-password':
          _errorMessage = 'Incorrect password';
          break;
        case 'invalid-email':
          _errorMessage = 'Invalid email address';
          break;
        case 'user-disabled':
          _errorMessage = 'This account has been disabled';
          break;
        case 'too-many-requests':
          _errorMessage = 'Too many failed attempts. Please try again later';
          break;
        default:
          _errorMessage = 'Login failed: ${e.message ?? 'Unknown error'}';
      }
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      // Handle error silently or log it
    }

    _isAuthenticated = false;
    _username = null;
    _errorMessage = null;
    _firebaseUser = null;
    _userData = null;

    // Clear auth status and last route
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isAuthenticated');
    await prefs.remove('username');
    await prefs.remove('lastRoute');

    // Save home as the last route so user goes to home on next visit
    await prefs.setString('lastRoute', '/home');

    notifyListeners();
  }

  /// Save the last route the user was on
  Future<void> saveLastRoute(String route) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lastRoute', route);
  }

  /// Get the last route the user was on
  Future<String?> getLastRoute() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('lastRoute');
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
