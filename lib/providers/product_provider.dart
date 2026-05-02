import 'package:flutter/material.dart';
import 'package:mobile_app/models/product_model.dart';
import 'package:mobile_app/network/api_service.dart';
import 'dart:typed_data';
import 'dart:async';

class ProductProvider with ChangeNotifier {
  List<Product> _products = [];
  bool _isLoading = false;
  Timer? _refreshTimer;

  ProductProvider() {
    _startAutoRefresh();
  }

  void _startAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      fetchProducts(userId: 0, isSilent: true);
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  List<Product> get products => _products;
  bool get isLoading => _isLoading;

  // Products belonging to the logged-in user
  List<Product> userProducts(int userId) {
    return _products.where((p) => p.userId == userId).toList();
  }

  Future<void> fetchProducts({int userId = 0, bool isSilent = false}) async {
    if (!isSilent) {
      _isLoading = true;
      notifyListeners();
    }
    try {
      final response = await ApiService.getProducts(userId: userId);
      if (response['success'] == true) {
        final List<dynamic> data = response['data'];
        _products = data.map((json) => Product.fromJson(json)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error fetching products: $e");
    } finally {
      if (!isSilent) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> toggleLike(int userId, int productId) async {
    try {
      final response = await ApiService.toggleLike(userId, productId);
      if (response['success'] == true) {
        // Find and update local product status immediately for smoothness
        final index = _products.indexWhere((p) => p.id == productId);
        if (index != -1) {
          final p = _products[index];
          final isNowLiked = response['status'] == 'liked';
          _products[index] = Product(
            id: p.id,
            userId: p.userId,
            name: p.name,
            category: p.category,
            price: p.price,
            quantity: p.quantity,
            unit: p.unit,
            description: p.description,
            imagePath: p.imagePath,
            region: p.region,
            zone: p.zone,
            status: p.status,
            createdAt: p.createdAt,
            owner: p.owner,
            likesCount: isNowLiked ? p.likesCount + 1 : p.likesCount - 1,
            commentsCount: p.commentsCount,
            isLiked: isNowLiked,
          );
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint("Error toggling like: $e");
    }
  }

  Future<Map<String, dynamic>> addProduct({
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
    _isLoading = true;
    notifyListeners();

    try {
      final result = await ApiService.addProduct(
        userId: userId,
        name: name,
        category: category,
        price: price,
        quantity: quantity,
        unit: unit,
        description: description,
        region: region,
        zone: zone,
        imageBytes: imageBytes,
      );

      if (result['success'] == true) {
        await fetchProducts(); // Refresh list
      }
      return result;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> updateProduct({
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
    _isLoading = true;
    notifyListeners();

    try {
      final result = await ApiService.updateProduct(
        productId: productId,
        userId: userId,
        name: name,
        category: category,
        price: price,
        quantity: quantity,
        unit: unit,
        description: description,
        imageBytes: imageBytes,
      );

      if (result['success'] == true) {
        await fetchProducts(); // Refresh list
      }
      return result;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> confirmOrder({
    required int buyerId,
    required int sellerId,
    required int productId,
    required double quantity,
    required double totalPrice,
    Uint8List? screenshotBytes,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await ApiService.createOrder(
        buyerId: buyerId,
        sellerId: sellerId,
        productId: productId,
        quantity: quantity,
        totalPrice: totalPrice,
        screenshotBytes: screenshotBytes,
      );

      if (result['success'] == true) {
        await fetchProducts(); // Refresh to update stock count
      }
      return result;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Like / Comment Logic
  Future<Map<String, dynamic>> addComment({
    required int userId,
    required int productId,
    required String comment,
  }) async {
    try {
      final response = await ApiService.addComment(
        userId: userId,
        productId: productId,
        comment: comment,
      );
      if (response['success'] == true) {
        // Find and increment comment count locally
        final index = _products.indexWhere((p) => p.id == productId);
        if (index != -1) {
          final p = _products[index];
          _products[index] = Product(
            id: p.id,
            userId: p.userId,
            name: p.name,
            category: p.category,
            price: p.price,
            quantity: p.quantity,
            unit: p.unit,
            description: p.description,
            imagePath: p.imagePath,
            region: p.region,
            zone: p.zone,
            status: p.status,
            createdAt: p.createdAt,
            owner: p.owner,
            likesCount: p.likesCount,
            commentsCount: p.commentsCount + 1,
            isLiked: p.isLiked,
          );
          notifyListeners();
        }
      }
      return response;
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<List<dynamic>> fetchComments(int productId) async {
    try {
      final response = await ApiService.getComments(productId);
      if (response['success'] == true) {
        return response['data'];
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}

