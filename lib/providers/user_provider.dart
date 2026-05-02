import 'package:flutter/material.dart';
import 'package:mobile_app/models/user_model.dart';
import 'package:mobile_app/network/api_service.dart';
import 'dart:async';

class UserProvider with ChangeNotifier {
  User? _currentUser;
  List<User> _pendingUsers = [];
  List<User> _allUsers = [];
  List<dynamic> _allTransactions = [];
  bool _isLoading = false;
  List<dynamic> _reports = [];
  Map<String, int> _adminStats = {
    'total_users': 0,
    'pending_approval': 0,
    'active_trades': 0,
  };
  String? _error;
  Timer? _adminRefreshTimer;

  UserProvider() {
    _startAdminAutoRefresh();
  }

  void _startAdminAutoRefresh() {
    _adminRefreshTimer?.cancel();
    _adminRefreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (_currentUser != null && _currentUser!.role == UserRole.admin) {
        fetchReports(isSilent: true);
        fetchAdminStats(isSilent: true);
        fetchPendingUsers(isSilent: true);
      }
    });
  }

  @override
  void dispose() {
    _adminRefreshTimer?.cancel();
    super.dispose();
  }

  User? get currentUser => _currentUser;
  List<User> get pendingUsers => _pendingUsers;
  List<User> get allUsers => _allUsers;
  List<dynamic> get allTransactions => _allTransactions;
  bool get isLoading => _isLoading;
  Map<String, int> get adminStats => _adminStats;
  List<dynamic> get reports => _reports;
  String? get error => _error;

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
  Future<void> fetchPendingUsers({bool isSilent = false}) async {
    if (!isSilent) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      final response = await ApiService.getPendingUsers();
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        _pendingUsers = data.map((json) => User.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint("Error fetching pending users: $e");
    } finally {
      if (!isSilent) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  // Fetch all users for admin
  Future<void> fetchAllUsers() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.getAllUsers();
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        _allUsers = data.map((json) => User.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint("Error fetching all users: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch stats for admin dashboard
  Future<void> fetchAdminStats({bool isSilent = false}) async {
    try {
      final response = await ApiService.getAdminStats();
      if (response['success'] == true && response['data'] != null) {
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

  // Fetch all reports for admin
  Future<void> fetchReports({bool isSilent = false}) async {
    if (!isSilent) {
      _isLoading = true;
      notifyListeners();
    }
    try {
      final response = await ApiService.getReports();
      if (response['success'] == true && response['data'] != null) {
        _reports = response['data'];
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error fetching reports: $e");
    } finally {
      if (!isSilent) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  // Mark all reports from a specific user as read
  Future<void> markReportsRead(int userId) async {
    try {
      final response = await ApiService.markReportsRead(userId);
      if (response['success'] == true) {
        // Update local state: find all reports for this user and set is_read = 1
        for (var report in _reports) {
          if (report['user_id'] == userId) {
            report['is_read'] = 1;
          }
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error marking reports as read: $e");
    }
  }

  // Send a report from user
  Future<Map<String, dynamic>> sendReport(String message) async {
    if (_currentUser == null) return {'success': false, 'message': 'Not logged in'};
    _isLoading = true;
    notifyListeners();
    try {
      return await ApiService.sendReport(_currentUser!.id, message);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch all transactions for admin
  Future<void> fetchAllTransactions() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await ApiService.getAllTransactions();
      if (response['success'] == true && response['data'] != null) {
        _allTransactions = response['data'];
      }
    } catch (e) {
      debugPrint("Error fetching all transactions: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Approve or Reject user
  Future<Map<String, dynamic>> updateStatus(
    int userId,
    String status, {
    String? rejectionReason,
  }) async {
    try {
      final response = await ApiService.updateUserStatus(
        userId,
        status,
        rejectionReason: rejectionReason,
      );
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

  // Add a new Admin
  Future<bool> addAdmin({
    required String fullName,
    required String phoneNumber,
    required String password,
    String? email,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await ApiService.addAdmin(
        fullName: fullName,
        phoneNumber: phoneNumber,
        password: password,
        email: email,
      );
      if (response['success'] == true) {
        fetchAllUsers(); // refresh the users list
        return true;
      } else {
        _error = response['message'] ?? 'Failed to create admin';
        return false;
      }
    } catch (e) {
      _error = 'Connection failed: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Edit Profile
  Future<Map<String, dynamic>> updateProfile({
    required String fullName,
    required String region,
    required String zone,
    required String wereda,
    String? bankName,
    String? accountNumber,
  }) async {
    if (_currentUser == null) return {'success': false, 'message': 'Not logged in'};
    try {
      final response = await ApiService.updateProfile(
        userId: _currentUser!.id,
        fullName: fullName,
        region: region,
        zone: zone,
        wereda: wereda,
        bankName: bankName,
        accountNumber: accountNumber,
      );
      if (response['success'] == true && response['user'] != null) {
        _currentUser = User.fromJson(response['user']);
        notifyListeners();
      }
      return response;
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Change Password
  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_currentUser == null) return {'success': false, 'message': 'Not logged in'};
    try {
      return await ApiService.changePassword(
        userId: _currentUser!.id,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Upload Profile Image
  Future<Map<String, dynamic>> uploadProfileImage(String imagePath) async {
    if (_currentUser == null) return {'success': false, 'message': 'Not logged in'};
    try {
      final response = await ApiService.uploadProfileImage(_currentUser!.id, imagePath);
      if (response['success'] == true && response['image_path'] != null) {
        _currentUser = _currentUser!.copyWith(digitalIdPath: response['image_path']);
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

