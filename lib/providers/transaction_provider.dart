import 'package:flutter/material.dart';
import '../services/api_service.dart';

class Transaction {
  final int id;
  final int buyerId;
  final int sellerId;
  final int productId;
  final double quantity;
  final double totalPrice;
  final String status;
  final DateTime date;
  final String productName;
  final String? partnerName;
  final String unit;

  Transaction({
    required this.id,
    required this.buyerId,
    required this.sellerId,
    required this.productId,
    required this.quantity,
    required this.totalPrice,
    required this.status,
    required this.date,
    required this.productName,
    this.partnerName,
    required this.unit,
  });

  factory Transaction.fromJson(Map<String, dynamic> json, String role) {
    return Transaction(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      buyerId: int.tryParse(json['buyer_id']?.toString() ?? '') ?? 0,
      sellerId: int.tryParse(json['seller_id']?.toString() ?? '') ?? 0,
      productId: int.tryParse(json['product_id']?.toString() ?? '') ?? 0,
      quantity: double.tryParse(json['quantity']?.toString() ?? '') ?? 0.0,
      totalPrice: double.tryParse(json['total_price']?.toString() ?? '') ?? 0.0,
      status: json['payment_status'] ?? 'pending',
      date: json['transaction_date'] != null
          ? DateTime.tryParse(json['transaction_date'].toString()) ??
                DateTime.now()
          : DateTime.now(),
      productName: json['product_name'] ?? 'Product',
      partnerName: role == 'seller' ? json['buyer_name'] : json['seller_name'],
      unit: json['unit'] ?? 'kg',
    );
  }
}

class TransactionProvider with ChangeNotifier {
  List<Transaction> _orders = [];
  bool _isLoading = false;

  List<Transaction> get orders => _orders;
  bool get isLoading => _isLoading;

  Future<void> fetchOrders(int userId, String role) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.getOrders(userId, role);
      if (response['success'] == true) {
        final List<dynamic> data = response['data'];
        _orders = data.map((json) => Transaction.fromJson(json, role)).toList();
      }
    } catch (e) {
      debugPrint("Error fetching orders: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
