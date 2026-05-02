import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService {
  // -------------------------------------------------------
  // Configuration
  // -------------------------------------------------------
  static const bool useProduction = false; // Set to true for deployment
  static const String productionUrl = 'https://your-infinityfree-domain.com/backend/api';
  static const String localUrl = 'http://localhost/Final_project/mobile_app/backend/api';
  static const String mobileDevUrl = 'http://192.168.137.16/Final_project/mobile_app/backend/api';

  static String _customBaseUrl = '';

  static void setBaseUrl(String url) {
    var normalized = url.trim();
    if (normalized.endsWith('/')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    if (!normalized.startsWith('http')) normalized = 'http://$normalized';
    if (!normalized.endsWith('/api')) {
      normalized = '$normalized/backend/api';
    }
    _customBaseUrl = normalized;
  }

  static String get _baseUrl {
    if (_customBaseUrl.isNotEmpty) return _customBaseUrl;
    if (useProduction) return productionUrl;
    if (kIsWeb) return localUrl;
    return mobileDevUrl;
  }

  static String get imageBaseUrl {
    // Points to the 'backend' directory where 'uploads' folder resides
    return _baseUrl.substring(0, _baseUrl.lastIndexOf('/api'));
  }

  // Generic POST method
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    try {
      final uri = Uri.parse('$_baseUrl/$endpoint');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode(data),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        return {
          'status': 'error',
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'status': 'error',
        'message':
            'Connection failed to ${Uri.parse('$_baseUrl/$endpoint')}: $e',
      };
    }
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
    required String wereda,
    String? bankName,
    String? accountNumber,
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
      request.fields['wereda'] = wereda;
      if (bankName != null && bankName.isNotEmpty)
        request.fields['bank_name'] = bankName;
      if (accountNumber != null && accountNumber.isNotEmpty)
        request.fields['account_number'] = accountNumber;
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
        'message':
            'Connection failed to ${Uri.parse('$_baseUrl/auth/register.php')}. Error: $e',
      };
    }
  }

  // =====================
  //  NETWORK DIAGNOSIS
  // =====================
  static Future<String> diagnoseConnection() async {
    final List<String> testIps = [
      '10.0.2.2', // Standard Android Emulator
      '127.0.0.1', // Localhost (Desktop)
      '10.42.0.225', // Their Previous IP
      '192.168.1.5', // Example Home IP
      '10.0.3.2', // Genymotion
    ];

    String report = "Connection Diagnosis:\n";
    for (var ip in testIps) {
      try {
        final url =
            'http://$ip/Final_project/mobile_app/backend/api/auth/login.php';
        final response = await http
            .get(Uri.parse(url))
            .timeout(const Duration(seconds: 3));
        report += "✅ $ip: Connected (HTTP ${response.statusCode})\n";
      } catch (e) {
        report += "❌ $ip: Failed ($e)\n";
      }
    }
    return report;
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
        'message':
            'Connection failed to ${Uri.parse('$_baseUrl/auth/login.php')}.\n\nTip: Ensure XAMPP is running and your project folder is named "Final_project".\nError: $e',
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

  static Future<Map<String, dynamic>> addAdmin({
    required String fullName,
    required String phoneNumber,
    required String password,
    String? email,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/admin/add_admin.php');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'full_name': fullName,
          'phone_number': phoneNumber,
          'password': password,
          if (email != null && email.isNotEmpty) 'email': email,
        }),
      ).timeout(const Duration(seconds: 30));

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

  static Future<Map<String, dynamic>> getAllUsers() async {
    try {
      final uri = Uri.parse('$_baseUrl/admin/get_all_users.php');
      final response = await http.get(uri).timeout(const Duration(seconds: 30));
      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> getAllTransactions() async {
    try {
      final uri = Uri.parse('$_baseUrl/admin/get_all_transactions.php');
      final response = await http.get(uri).timeout(const Duration(seconds: 30));
      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  // =====================
  //  ADMIN: APPROVE USER
  // =====================
  static Future<Map<String, dynamic>> updateUserStatus(
    int userId,
    String status, {
    String? rejectionReason,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/admin/approve_user.php');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'user_id': userId,
              'status': status,
              'rejection_reason': rejectionReason,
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
  //  USER PROFILE
  // =====================
  static Future<Map<String, dynamic>> updateProfile({
    required int userId,
    required String fullName,
    required String region,
    required String zone,
    required String wereda,
    String? bankName,
    String? accountNumber,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/users/update_profile.php');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'user_id': userId,
              'full_name': fullName,
              'region': region,
              'zone': zone,
              'wereda': wereda,
              'bank_name': bankName,
              'account_number': accountNumber,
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

  static Future<Map<String, dynamic>> changePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/users/change_password.php');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'user_id': userId,
              'current_password': currentPassword,
              'new_password': newPassword,
            }),
          )
          .timeout(const Duration(seconds: 30));

      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> uploadProfileImage(
    int userId,
    String imagePath,
  ) async {
    try {
      final uri = Uri.parse('$_baseUrl/users/upload_profile_image.php');
      var request = http.MultipartRequest('POST', uri);
      request.fields['user_id'] = userId.toString();
      request.files.add(
        await http.MultipartFile.fromPath('profile_image', imagePath),
      );

      var streamedResponse = await request.send().timeout(
        const Duration(seconds: 60),
      );
      var response = await http.Response.fromStream(streamedResponse);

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
  //  ADMqIN: POST PRICES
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
  static Future<Map<String, dynamic>> getProducts({int userId = 0}) async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/products/get_products.php?user_id=$userId',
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
  //  LIKE / COMMENT APIs
  // =====================
  static Future<Map<String, dynamic>> toggleLike(
    int userId,
    int productId,
  ) async {
    try {
      final uri = Uri.parse('$_baseUrl/products/toggle_like.php');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'user_id': userId, 'product_id': productId}),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> addComment({
    required int userId,
    required int productId,
    required String comment,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/products/add_comment.php');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'user_id': userId,
          'product_id': productId,
          'comment': comment,
        }),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> getComments(int productId) async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/products/get_comments.php?product_id=$productId',
      );
      final response = await http.get(uri);
      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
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
  //  PRODUCTS: UPDATE
  // =====================
  static Future<Map<String, dynamic>> updateProduct({
    required int productId,
    required int userId,
    String? name,
    String? category,
    double? price,
    double? quantity,
    String? unit,
    String? description,
    Uint8List? imageBytes,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/products/update_product.php');
      final request = http.MultipartRequest('POST', uri);

      request.fields['product_id'] = productId.toString();
      request.fields['user_id'] = userId.toString();
      if (name != null) request.fields['name'] = name;
      if (category != null) request.fields['category'] = category;
      if (price != null) request.fields['price'] = price.toString();
      if (quantity != null) request.fields['quantity'] = quantity.toString();
      if (unit != null) request.fields['unit'] = unit;
      if (description != null) request.fields['description'] = description;

      if (imageBytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            imageBytes,
            filename:
                'product_update_${DateTime.now().millisecondsSinceEpoch}.jpg',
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
    Uint8List? screenshotBytes,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/transactions/create_order.php');
      final request = http.MultipartRequest('POST', uri);

      request.fields['buyer_id'] = buyerId.toString();
      request.fields['seller_id'] = sellerId.toString();
      request.fields['product_id'] = productId.toString();
      request.fields['quantity'] = quantity.toString();
      request.fields['total_price'] = totalPrice.toString();

      if (screenshotBytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'screenshot',
            screenshotBytes,
            filename: 'screenshot.jpg',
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
    Uint8List? imageBytes,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/chat/send_message.php');
      final request = http.MultipartRequest('POST', uri);

      request.fields['sender_id'] = senderId.toString();
      request.fields['receiver_id'] = receiverId.toString();
      request.fields['message'] = message;

      if (imageBytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            imageBytes,
            filename: 'chat_${DateTime.now().millisecondsSinceEpoch}.jpg',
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

  static Future<Map<String, dynamic>> updateDeliveryStatus({
    required int transactionId,
    required String status,
    int? transporterId,
  }) async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/transactions/update_delivery_status.php',
      );
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'transaction_id': transactionId,
              'status': status,
              'transporter_id': transporterId,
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

  static Future<Map<String, dynamic>> assignManualTransporter({
    required int transactionId,
    required String transporterName,
    required String transporterPhone,
    required String transporterPlate,
  }) async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/transport/assign_manual_transporter.php',
      );
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'transaction_id': transactionId,
              'transporter_name': transporterName,
              'transporter_phone': transporterPhone,
              'transporter_plate': transporterPlate,
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        return {
          'status': 'error',
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'status': 'error', 'message': 'Connection failed: $e'};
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

  static Future<Map<String, dynamic>> getUnassignedOrders() async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/transactions/get_unassigned_orders.php?t=${DateTime.now().millisecondsSinceEpoch}',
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
        '$_baseUrl/transactions/get_orders.php?user_id=$userId&role=$role&t=${DateTime.now().millisecondsSinceEpoch}',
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
    String? userWereda,
    String? userZone,
    String? userRegion,
  }) async {
    try {
      String query = "";
      if (region != null) query += "region=$region&";
      if (zone != null) query += "zone=$zone&";
      if (userWereda != null) query += "user_wereda=$userWereda&";
      if (userZone != null) query += "user_zone=$userZone&";
      if (userRegion != null) query += "user_region=$userRegion&";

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

  static Future<Map<String, dynamic>> deleteTransactions({
    required int userId,
    required String role,
    required String date,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/transactions/delete_transactions.php');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'user_id': userId, 'role': role, 'date': date}),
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

  static Future<Map<String, dynamic>> markMessagesAsRead(
    int userId,
    int otherUserId,
  ) async {
    try {
      final uri = Uri.parse('$_baseUrl/chat/mark_as_read.php');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'user_id': userId,
              'other_user_id': otherUserId,
            }),
          )
          .timeout(const Duration(seconds: 30));
      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> markOrdersAsViewed(
    int userId,
    String role,
  ) async {
    try {
      final uri = Uri.parse('$_baseUrl/transactions/mark_as_viewed.php');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'user_id': userId, 'role': role}),
          )
          .timeout(const Duration(seconds: 30));
      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // =====================
  //  REPORTS APIs
  // =====================
  static Future<Map<String, dynamic>> sendReport(int userId, String message) async {
    return await post('users/send_report.php', {
      'user_id': userId,
      'message': message,
    });
  }

  static Future<Map<String, dynamic>> getReports() async {
    try {
      final uri = Uri.parse('$_baseUrl/admin/get_reports.php');
      final response = await http.get(uri).timeout(const Duration(seconds: 30));
      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> markReportsRead(int userId) async {
    return await post('admin/mark_reports_read.php', {'user_id': userId});
  }

  // =====================
  //  ANNOUNCEMENT APIs
  // =====================
  static Future<Map<String, dynamic>> sendAnnouncement(String message) async {
    return await post('admin/send_announcement.php', {'message': message});
  }

  static Future<Map<String, dynamic>> getAnnouncements(int userId) async {
    try {
      final uri = Uri.parse('$_baseUrl/users/get_announcements.php?user_id=$userId');
      final response = await http.get(uri).timeout(const Duration(seconds: 30));
      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> markAnnouncementAsSeen(int userId, int announcementId) async {
    return await post('users/mark_announcement_seen.php', {
      'user_id': userId,
      'announcement_id': announcementId,
    });
  }
}
