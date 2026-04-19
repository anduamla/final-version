import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService {
  // -------------------------------------------------------
  // Automatically adjust base URL for Web vs Mobile
  // -------------------------------------------------------
  static String get _baseUrl {
    if (kIsWeb) {
      return 'http://localhost/Antigravity_project/mobile_app/backend/api';
    }
    // For Android Emulator
    return 'http://10.0.2.2/Antigravity_project/mobile_app/backend/api';
  }

  static String get imageBaseUrl {
    // Points to the 'backend' directory where 'uploads' folder resides
    return _baseUrl.substring(0, _baseUrl.lastIndexOf('/api') + 1);
  }

  // =====================
  //  REGISTER USER
  // =====================
  static Future<Map<String, dynamic>> registerUser({
    required String fullName,
    required String phoneNumber,
    required String password,
    required String role,
    required String region,
    required String zone,
    String? email,
    String? carPlateNumber,
    required Uint8List digitalIdBytes,
    Uint8List? licenseBytes,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/auth/register.php');
      final request = http.MultipartRequest('POST', uri);

      // Add text fields
      request.fields['full_name'] = fullName;
      request.fields['phone_number'] = phoneNumber;
      request.fields['password'] = password;
      request.fields['role'] = role;
      request.fields['region'] = region;
      request.fields['zone'] = zone;
      if (email != null && email.isNotEmpty) request.fields['email'] = email;
      if (carPlateNumber != null && carPlateNumber.isNotEmpty) {
        request.fields['car_plate_number'] = carPlateNumber;
      }

      // Add image bytes
      request.files.add(
        http.MultipartFile.fromBytes(
          'digital_id',
          digitalIdBytes,
          filename: 'digital_id.jpg',
        ),
      );

      if (licenseBytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'license',
            licenseBytes,
            filename: 'license.jpg',
          ),
        );
      }

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 30),
      );
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection failed. Make sure XAMPP is running. Error: $e',
      };
    }
  }

  // =====================
  //  LOGIN USER
  // =====================
  static Future<Map<String, dynamic>> loginUser({
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/auth/login.php');

      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'phone_number': phoneNumber,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection failed. Make sure XAMPP is running.',
      };
    }
  }

  // =====================
  //  ADMIN: PENDING USERS
  // =====================
  static Future<Map<String, dynamic>> getPendingUsers() async {
    try {
      final uri = Uri.parse('$_baseUrl/admin/get_pending_users.php');
      final response = await http.get(uri).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  // =====================
  //  ADMIN: APPROVE USER
  // =====================
  static Future<Map<String, dynamic>> updateUserStatus(
    int userId,
    String status,
  ) async {
    try {
      final uri = Uri.parse('$_baseUrl/admin/approve_user.php');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'user_id': userId, 'status': status}),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  // =====================
  //  ADMIN: POST PRICES
  // =====================
  static Future<Map<String, dynamic>> postMarketPrices(
    List<Map<String, dynamic>> prices,
  ) async {
    try {
      final uri = Uri.parse('$_baseUrl/admin/post_market_price.php');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode(prices),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  // =====================
  //  ADMIN: DELETE PRICE
  // =====================
  static Future<Map<String, dynamic>> deleteMarketPrice(int id) async {
    try {
      final uri = Uri.parse('$_baseUrl/admin/delete_market_price.php');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'id': id}),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  // =====================
  //  MARKET: GET PRICES
  // =====================
  static Future<Map<String, dynamic>> getMarketPrices() async {
    try {
      final uri = Uri.parse('$_baseUrl/market/get_prices.php');
      final response = await http.get(uri).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  // =====================
  //  PRODUCTS: GET ALL
  // =====================
  static Future<Map<String, dynamic>> getProducts() async {
    try {
      final uri = Uri.parse('$_baseUrl/products/get_products.php');
      final response = await http.get(uri).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  // =====================
  //  PRODUCTS: ADD NEW
  // =====================
  static Future<Map<String, dynamic>> addProduct({
    required int userId,
    required String name,
    required String category,
    required double price,
    required double quantity,
    required String unit,
    String? description,
    required String region,
    required String zone,
    Uint8List? imageBytes,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/products/add_product.php');
      final request = http.MultipartRequest('POST', uri);

      request.fields['user_id'] = userId.toString();
      request.fields['name'] = name;
      request.fields['category'] = category;
      request.fields['price'] = price.toString();
      request.fields['quantity'] = quantity.toString();
      request.fields['unit'] = unit;
      request.fields['region'] = region;
      request.fields['zone'] = zone;
      if (description != null) request.fields['description'] = description;

      if (imageBytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            imageBytes,
            filename: 'product_${DateTime.now().millisecondsSinceEpoch}.jpg',
          ),
        );
      }

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 30),
      );
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  // =====================
  //  TRANSACTIONS: CREATE
  // =====================
  static Future<Map<String, dynamic>> createOrder({
    required int buyerId,
    required int sellerId,
    required int productId,
    required double quantity,
    required double totalPrice,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/transactions/create_order.php');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'buyer_id': buyerId,
              'seller_id': sellerId,
              'product_id': productId,
              'quantity': quantity,
              'total_price': totalPrice,
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  // =====================
  //  CHAT: MESSAGES
  // =====================
  static Future<Map<String, dynamic>> getMessages({
    required int userId,
    required int otherUserId,
  }) async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/chat/get_messages.php?user_id=$userId&other_user_id=$otherUserId',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> sendMessage({
    required int senderId,
    required int receiverId,
    required String message,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/chat/send_message.php');
      final response = await http
          .post(
            uri,
            body: {
              'sender_id': senderId.toString(),
              'receiver_id': receiverId.toString(),
              'message': message,
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> editMessage({
    required int messageId,
    required int senderId,
    required String newMessage,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/chat/edit_message.php');
      final response = await http
          .post(
            uri,
            body: {
              'message_id': messageId.toString(),
              'sender_id': senderId.toString(),
              'new_message': newMessage,
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> deleteMessage({
    required int messageId,
    required int senderId,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/chat/delete_message.php');
      final response = await http
          .post(
            uri,
            body: {
              'message_id': messageId.toString(),
              'sender_id': senderId.toString(),
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> getConversations(int userId) async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/chat/get_conversations.php?user_id=$userId',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> getOrders(int userId, String role) async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/transactions/get_orders.php?user_id=$userId&role=$role',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  // =====================
  //  TRANSPORTERS: GET
  // =====================
  static Future<Map<String, dynamic>> getTransporters({
    String? region,
    String? zone,
  }) async {
    try {
      String query = "";
      if (region != null) query += "region=$region&";
      if (zone != null) query += "zone=$zone&";

      final uri = Uri.parse('$_baseUrl/users/get_transporters.php?$query');
      final response = await http.get(uri).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  // =====================
  //  ADMIN: GET STATS
  // =====================
  static Future<Map<String, dynamic>> getAdminStats() async {
    try {
      final uri = Uri.parse('$_baseUrl/admin/get_stats.php');
      final response = await http.get(uri).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }
}
