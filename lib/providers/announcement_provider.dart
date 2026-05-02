import 'package:flutter/material.dart';
import 'package:mobile_app/network/api_service.dart';
import 'dart:async';

class AnnouncementProvider with ChangeNotifier {
  List<dynamic> _announcements = [];
  bool _isLoading = false;
  Timer? _refreshTimer;

  void startAutoRefresh(int userId) {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      fetchAnnouncements(userId, silent: true);
    });
  }

  void stopAutoRefresh() {
    _refreshTimer?.cancel();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  List<dynamic> get announcements => _announcements;
  bool get isLoading => _isLoading;

  int get unreadCount {
    return _announcements.where((a) => a['is_seen'] == 0 || a['is_seen'] == false || a['is_seen'] == "0").length;
  }

  Future<void> fetchAnnouncements(int userId, {bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      final response = await ApiService.getAnnouncements(userId);
      if (response['success'] == true && response['data'] != null) {
        _announcements = response['data'];
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error fetching announcements: $e");
    } finally {
      if (!silent) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<Map<String, dynamic>> sendAnnouncement(String message) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await ApiService.sendAnnouncement(message);
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsSeen(int userId, int announcementId) async {
    try {
      final response = await ApiService.markAnnouncementAsSeen(userId, announcementId);
      if (response['success'] == true) {
        // Update local state
        for (var a in _announcements) {
          if (a['id'] == announcementId) {
            a['is_seen'] = 1;
            break;
          }
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error marking announcement as seen: $e");
    }
  }
}

