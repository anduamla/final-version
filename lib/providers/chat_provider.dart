import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:mobile_app/models/message_model.dart';
import 'package:mobile_app/network/api_service.dart';
import 'dart:async';

class ChatProvider with ChangeNotifier {
  Map<int, List<Message>> _messagesByChat = {};
  List<Map<String, dynamic>> _conversations = [];
  bool _isLoading = false;
  Timer? _refreshTimer;

  void startAutoRefresh(int userId) {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      fetchConversations(userId, silent: true);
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

  List<Message> getMessages(int otherUserId) => _messagesByChat[otherUserId] ?? [];
  List<Map<String, dynamic>> get conversations => _conversations;
  bool get hasNewMessages => unreadCount > 0;
  int get unreadCount {
    int count = 0;
    for (var conv in _conversations) {
      count += int.tryParse(conv['unread_count']?.toString() ?? '0') ?? 0;
    }
    return count;
  }

  bool get isLoading => _isLoading;

  void markMessagesAsRead() {
    // Local clear for immediate UI feedback
    for (var i = 0; i < _conversations.length; i++) {
      _conversations[i]['unread_count'] = 0;
    }
    notifyListeners();
  }

  Future<void> markAsRead(int userId, int otherUserId) async {
    try {
      final response = await ApiService.markMessagesAsRead(userId, otherUserId);
      if (response['success'] == true) {
        for (var i = 0; i < _conversations.length; i++) {
          if (int.tryParse(_conversations[i]['id'].toString()) == otherUserId) {
            _conversations[i]['unread_count'] = 0;
            break;
          }
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error marking messages as read: $e");
    }
  }

  Future<void> fetchMessages(int userId, int otherUserId, {bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      final response = await ApiService.getMessages(
        userId: userId,
        otherUserId: otherUserId,
      );
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        final newMessages = data.map((json) => Message.fromJson(json)).toList();

        _messagesByChat[otherUserId] = newMessages;
      }
    } catch (e) {
      debugPrint("Error fetching messages: $e");
    } finally {
      if (!silent) {
        _isLoading = false;
      }
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> sendMessage({
    required int senderId,
    required int receiverId,
    required String text,
    Uint8List? imageBytes,
  }) async {
    try {
      final response = await ApiService.sendMessage(
        senderId: senderId,
        receiverId: receiverId,
        message: text,
        imageBytes: imageBytes,
      );
      if (response['success'] == true) {
        await fetchMessages(senderId, receiverId);
      }
      return response;
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> editMessage({
    required int messageId,
    required int senderId,
    required int receiverId,
    required String newText,
  }) async {
    try {
      final response = await ApiService.editMessage(
        messageId: messageId,
        senderId: senderId,
        newMessage: newText,
      );
      if (response['success'] == true) {
        await fetchMessages(senderId, receiverId);
      }
      return response;
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> deleteMessage({
    required int messageId,
    required int senderId,
    required int receiverId,
  }) async {
    try {
      final response = await ApiService.deleteMessage(
        messageId: messageId,
        senderId: senderId,
      );
      if (response['success'] == true) {
        await fetchMessages(senderId, receiverId);
      }
      return response;
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<void> fetchConversations(int userId, {bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      final response = await ApiService.getConversations(userId);
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        final newConversations = List<Map<String, dynamic>>.from(data);

        // If we have more conversations than before, or if the latest message in any has changed
        if (newConversations.length > _conversations.length) {
          // New conversation
        } else {
          // Check if the last message content in any conversation has changed
          for (int i = 0; i < newConversations.length; i++) {
            if (i < _conversations.length) {
              if (newConversations[i]['last_message'] !=
                  _conversations[i]['last_message']) {
                break;
              }
            }
          }
        }

        _conversations = newConversations;
      }
    } catch (e) {
      debugPrint("Error fetching conversations: $e");
    } finally {
      if (!silent) {
        _isLoading = false;
      }
      notifyListeners();
    }
  }
}

