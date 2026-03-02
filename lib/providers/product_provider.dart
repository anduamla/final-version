import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import 'dart:typed_data';

class ProductProvider with ChangeNotifier {
  List<Product> _products = [];
  bool _isLoading = false;

  List<Product> get products => _products;
  bool get isLoading => _isLoading;

  // Products belonging to the logged-in user
  List<Product> userProducts(int userId) {
    return _products.where((p) => p.userId == userId).toList();
  }

  Future<void> fetchProducts() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.getProducts();
      if (response['success'] == true) {
        final List<dynamic> data = response['data'];
        _products = data.map((json) => Product.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint("Error fetching products: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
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

  Future<Map<String, dynamic>> confirmOrder({
    required int buyerId,
    required int sellerId,
    required int productId,
    required double quantity,
    required double totalPrice,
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
}
