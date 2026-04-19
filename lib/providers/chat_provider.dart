import 'package:flutter/material.dart';
import '../models/message.dart';
import '../services/api_service.dart';

class ChatProvider with ChangeNotifier {
  List<Message> _messages = [];
  List<Map<String, dynamic>> _conversations = [];
  bool _hasNewMessages = false;
  bool _isLoading = false;

  List<Message> get messages => _messages;
  List<Map<String, dynamic>> get conversations => _conversations;
  bool get hasNewMessages => _hasNewMessages;
  bool get isLoading => _isLoading;

  void markMessagesAsRead() {
    _hasNewMessages = false;
    notifyListeners();
  }

  Future<void> fetchMessages(int userId, int otherUserId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.getMessages(
        userId: userId,
        otherUserId: otherUserId,
      );
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        final newMessages = data.map((json) => Message.fromJson(json)).toList();

        if (newMessages.length > _messages.length && _messages.isNotEmpty) {
          _hasNewMessages = true;
        }
        _messages = newMessages;
      }
    } catch (e) {
      debugPrint("Error fetching messages: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> sendMessage({
    required int senderId,
    required int receiverId,
    required String text,
  }) async {
    try {
      final response = await ApiService.sendMessage(
        senderId: senderId,
        receiverId: receiverId,
        message: text,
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

  Future<void> fetchConversations(int userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.getConversations(userId);
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        final newConversations = List<Map<String, dynamic>>.from(data);

        // If we have more conversations than before, or if the latest message in any has changed
        if (newConversations.length > _conversations.length) {
          _hasNewMessages = true;
        } else {
          // Check if the last message content in any conversation has changed
          for (int i = 0; i < newConversations.length; i++) {
            if (i < _conversations.length) {
              if (newConversations[i]['last_message'] !=
                  _conversations[i]['last_message']) {
                _hasNewMessages = true;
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
      _isLoading = false;
      notifyListeners();
    }
  }
}
