// lib/services/follow_service.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth_service.dart';

class FollowService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<String> _followers = [];
  List<String> _following = [];
  String? _currentUserId;

  int get followersCount => _followers.length;
  int get followingCount => _following.length;
  List<String> get followersList => _followers;
  List<String> get followingList => _following;

  void setCurrentUser(String userId) {
    _currentUserId = userId;
    _loadFollowData();
  }

  Future<void> _loadFollowData() async {
    if (_currentUserId == null) return;

    try {
      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(_currentUserId)
          .get();

      if (userDoc.exists) {
        Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
        _followers = List<String>.from(data['followers'] ?? []);
        _following = List<String>.from(data['following'] ?? []);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading follow data: $e');
    }
  }

  Future<void> followUser(String targetUserId) async {
    if (_currentUserId == null || _currentUserId == targetUserId) return;

    try {
      await _firestore.collection('users').doc(_currentUserId).update({
        'following': FieldValue.arrayUnion([targetUserId])
      });

      await _firestore.collection('users').doc(targetUserId).update({
        'followers': FieldValue.arrayUnion([_currentUserId])
      });

      _following.add(targetUserId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error following user: $e');
    }
  }

  Future<void> unfollowUser(String targetUserId) async {
    if (_currentUserId == null) return;

    try {
      await _firestore.collection('users').doc(_currentUserId).update({
        'following': FieldValue.arrayRemove([targetUserId])
      });

      await _firestore.collection('users').doc(targetUserId).update({
        'followers': FieldValue.arrayRemove([_currentUserId])
      });

      _following.remove(targetUserId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error unfollowing user: $e');
    }
  }

  bool isFollowing(String targetUserId) {
    return _following.contains(targetUserId);
  }

  Future<Map<String, dynamic>> getUserDetails(String userId) async {
    try {
      DocumentSnapshot userDoc = await _firestore.collection('users').doc(userId).get();
      if (userDoc.exists) {
        Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
        data['id'] = userId;
        data['isFollowing'] = isFollowing(userId);
        return data;
      }
    } catch (e) {
      debugPrint('Error getting user details: $e');
    }
    return {
      'id': userId,
      'username': userId,
      'fullName': 'User $userId',
      'isFollowing': isFollowing(userId),
    };
  }

  Future<List<Map<String, dynamic>>> getAllUsersExceptCurrent() async {
    if (_currentUserId == null) return [];

    try {
      QuerySnapshot users = await _firestore
          .collection('users')
          .get();

      return users.docs
          .where((doc) => doc.id != _currentUserId)
          .map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        data['isFollowing'] = isFollowing(doc.id);
        return data;
      }).toList();
    } catch (e) {
      debugPrint('Error getting users: $e');
      return [];
    }
  }

  void clearData() {
    _followers = [];
    _following = [];
    _currentUserId = null;
    notifyListeners();
  }
}