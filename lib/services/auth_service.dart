// lib/services/auth_service.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Map<String, dynamic>? _currentUser;
  bool _isLoading = false;

  Map<String, dynamic>? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;

  // Helper para i-convert ang Firestore document sa Map
  Map<String, dynamic> _convertDocument(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    Map<String, dynamic> result = {};

    data.forEach((key, value) {
      if (value is Timestamp) {
        result[key] = value.toDate().toIso8601String();
      } else {
        result[key] = value;
      }
    });

    result['id'] = doc.id;
    return result;
  }

  // Load saved session
  Future<void> loadSavedSession() async {
    _isLoading = true;
    notifyListeners();

    try {
      User? user = _auth.currentUser;
      if (user != null) {
        DocumentSnapshot userDoc = await _firestore
            .collection('users')
            .doc(user.uid)
            .get();

        if (userDoc.exists) {
          _currentUser = _convertDocument(userDoc);
          _currentUser!['email'] = user.email;
          print('✅ Loaded user: ${_currentUser!['username']}');
        }
      }
    } catch (e) {
      print('Error loading session: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Register new user
  Future<String?> register({
    required String username,
    required String email,
    required String password,
    String? fullName,
  }) async {
    try {
      // Validate email format
      if (!email.contains('@') || !email.contains('.')) {
        return 'Please enter a valid email address';
      }

      // Check if username exists
      QuerySnapshot usernameCheck = await _firestore
          .collection('users')
          .where('username', isEqualTo: username.toLowerCase())
          .limit(1)
          .get();

      if (usernameCheck.docs.isNotEmpty) {
        return 'Username already taken';
      }

      // Create user in Firebase Auth
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      String defaultFullName = fullName ?? username;

      // Save user to Firestore - NO Timestamp objects
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'username': username.toLowerCase(),
        'email': email.trim().toLowerCase(),
        'fullName': defaultFullName,
        'bio': '',
        'website': '',
        'location': '',
        'followers': [],
        'following': [],
        'createdAt': FieldValue.serverTimestamp(), // Ito lang ang Timestamp
      });

      // Get the saved user data
      DocumentSnapshot newUserDoc = await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      _currentUser = _convertDocument(newUserDoc);
      _currentUser!['email'] = userCredential.user!.email;

      await _saveCurrentSession();
      notifyListeners();

      return null;
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuth error: ${e.code}');
      if (e.code == 'email-already-in-use') {
        return 'Email already registered';
      } else if (e.code == 'invalid-email') {
        return 'Invalid email format';
      } else if (e.code == 'weak-password') {
        return 'Password is too weak';
      }
      return 'Registration failed: ${e.message}';
    } catch (e) {
      print('Registration error: $e');
      return 'Error: ${e.toString()}';
    }
  }

  // Login with email
  Future<String?> login(String email, String password) async {
    try {
      // Trim and validate email
      String trimmedEmail = email.trim();
      if (trimmedEmail.isEmpty) {
        return 'Please enter your email';
      }

      if (!trimmedEmail.contains('@')) {
        return 'Please enter a valid email address';
      }

      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );

      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      if (userDoc.exists) {
        _currentUser = _convertDocument(userDoc);
        _currentUser!['email'] = userCredential.user!.email;

        await _saveCurrentSession();
        notifyListeners();
        return null;
      }

      return 'User data not found';
    } on FirebaseAuthException catch (e) {
      print('Login error: ${e.code}');
      if (e.code == 'user-not-found') {
        return 'No account found with this email';
      } else if (e.code == 'wrong-password') {
        return 'Incorrect password';
      } else if (e.code == 'invalid-email') {
        return 'Invalid email format';
      } else if (e.code == 'invalid-credential') {
        return 'Invalid email or password';
      }
      return 'Login failed: ${e.message}';
    } catch (e) {
      print('Login error: $e');
      return 'An error occurred. Please try again.';
    }
  }

  // Login with username
  Future<String?> loginWithUsername(String username, String password) async {
    try {
      String trimmedUsername = username.trim().toLowerCase();
      if (trimmedUsername.isEmpty) {
        return 'Please enter your username';
      }

      QuerySnapshot userQuery = await _firestore
          .collection('users')
          .where('username', isEqualTo: trimmedUsername)
          .limit(1)
          .get();

      if (userQuery.docs.isEmpty) {
        return 'Username not found';
      }

      String email = userQuery.docs.first['email'];
      return await login(email, password);
    } catch (e) {
      print('Username login error: $e');
      return 'Invalid username or password';
    }
  }

  // Get all users - I-convert ang mga Timestamps
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      QuerySnapshot userSnapshot = await _firestore.collection('users').get();
      return userSnapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        Map<String, dynamic> result = {};

        data.forEach((key, value) {
          if (value is Timestamp) {
            result[key] = value.toDate().toIso8601String();
          } else {
            result[key] = value;
          }
        });

        result['id'] = doc.id;
        return result;
      }).toList();
    } catch (e) {
      print('Error getting users: $e');
      return [];
    }
  }

  // Update profile
  Future<void> updateProfile({
    required String displayName,
    required String bio,
    required String website,
    required String location,
    String? profileImagePath,
    String? profileImageBase64,
  }) async {
    try {
      if (_currentUser == null) return;

      Map<String, dynamic> updates = {
        'fullName': displayName,
        'bio': bio,
        'website': website,
        'location': location,
      };

      if (profileImagePath != null) {
        updates['profileImagePath'] = profileImagePath;
      }
      if (profileImageBase64 != null) {
        updates['profileImageBase64'] = profileImageBase64;
      }

      await _firestore.collection('users').doc(_currentUser!['id']).update(updates);

      _currentUser!.addAll(updates);
      await _saveCurrentSession();
      notifyListeners();
    } catch (e) {
      print('Error updating profile: $e');
    }
  }

  // Save current session - I-encode ng tama
  Future<void> _saveCurrentSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // I-encode lang ang simpleng data, hindi kasama ang Timestamp
      Map<String, dynamic> userToSave = {};
      _currentUser!.forEach((key, value) {
        if (value is! Timestamp && value is! DateTime) {
          userToSave[key] = value;
        } else if (value is DateTime) {
          userToSave[key] = value.toIso8601String();
        }
      });
      await prefs.setString('current_user', json.encode(userToSave));
    } catch (e) {
      print('Error saving session: $e');
    }
  }

  // Logout
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _auth.signOut();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('current_user');
      _currentUser = null;
      print('✅ User logged out');
    } catch (e) {
      print('Error logging out: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}