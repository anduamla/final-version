import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class UserProvider with ChangeNotifier {
  User? _currentUser;
  List<User> _pendingUsers = [];
  bool _isLoading = false;
  Map<String, int> _adminStats = {
    'total_users': 0,
    'pending_approval': 0,
    'active_trades': 0,
  };

  User? get currentUser => _currentUser;
  List<User> get pendingUsers => _pendingUsers;
  bool get isLoading => _isLoading;
  Map<String, int> get adminStats => _adminStats;

  void mockLogin(String name, String phone, UserRole role) {
    _currentUser = User(
      id: 1,
      fullName: name,
      phoneNumber: phone,
      role: role,
      status: 'approved',
    );
    notifyListeners();
  }

  // Real login integration
  Future<Map<String, dynamic>> login(String phone, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.loginUser(
        phoneNumber: phone,
        password: password,
      );
      if (response['success'] == true && response['data'] != null) {
        _currentUser = User.fromJson(response['data']['user']);
      }
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch pending users for admin
  Future<void> fetchPendingUsers() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.getPendingUsers();
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        _pendingUsers = data.map((json) => User.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint("Error fetching pending users: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch stats for admin dashboard
  Future<void> fetchAdminStats() async {
    try {
      final response = await ApiService.getAdminStats();
      if (response['success'] == true && response['data'] != null) {
        // Handle potential string-to-int conversion if needed,
        // but backend already sends ints.
        _adminStats = {
          'total_users': response['data']['total_users'] ?? 0,
          'pending_approval': response['data']['pending_approval'] ?? 0,
          'active_trades': response['data']['active_trades'] ?? 0,
        };
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error fetching admin stats: $e");
    }
  }

  // Approve or Reject user
  Future<Map<String, dynamic>> updateStatus(int userId, String status) async {
    try {
      final response = await ApiService.updateUserStatus(userId, status);
      if (response['success'] == true) {
        // Remove from pending list on success
        _pendingUsers.removeWhere((u) => u.id == userId);
        notifyListeners();
      }
      return response;
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  void logout() {
    _currentUser = null;
    _pendingUsers = [];
    notifyListeners();
  }
}
