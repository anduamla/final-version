import 'package:flutter/material.dart';
import 'package:mobile_app/network/api_service.dart';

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
  final String deliveryStatus;
  final bool isViewed;
  final int? transporterId;
  final String? productRegion;
  final String? productZone;
  final String? partnerPhone;
  final String? sellerZone;
  final String? buyerRegion;
  final String? buyerZone;
  final String? buyerWereda;
  final String? buyerName;
  final String? buyerPhone;
  final String? paymentScreenshot;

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
    required this.deliveryStatus,
    this.isViewed = false,
    this.transporterId,
    this.productRegion,
    this.productZone,
    this.partnerPhone,
    this.sellerZone,
    this.buyerRegion,
    this.buyerZone,
    this.buyerWereda,
    this.buyerName,
    this.buyerPhone,
    this.paymentScreenshot,
  });

  factory Transaction.fromJson(Map<String, dynamic> json, int currentUserId) {
    // If I am the seller, the partner is the buyer. Otherwise, the partner is the seller.
    final bool isSeller = json['seller_id'].toString() == currentUserId.toString();
    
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
      partnerName: isSeller ? json['buyer_name'] : json['seller_name'],
      unit: json['unit'] ?? 'kg',
      deliveryStatus: json['delivery_status'] ?? 'pending',
      isViewed:
          json['is_viewed'] == 1 ||
          json['is_viewed'] == '1' ||
          json['is_viewed'] == true,
      transporterId: int.tryParse(json['transporter_id']?.toString() ?? ''),
      productRegion: json['product_region'],
      productZone: json['product_zone'],
      partnerPhone: isSeller ? json['buyer_phone'] : json['seller_phone'],
      sellerZone: json['seller_zone'],
      buyerRegion: json['buyer_region'],
      buyerZone: json['buyer_zone'],
      buyerWereda: json['buyer_wereda'],
      buyerName: json['buyer_name'],
      buyerPhone: json['buyer_phone'],
      paymentScreenshot: json['payment_screenshot'],
    );
  }
}

class TransactionProvider with ChangeNotifier {
  List<Transaction> _orders = [];
  List<Transaction> _unassignedOrders = [];
  bool _isLoading = false;

  List<Transaction> get orders => _orders;
  List<Transaction> get unassignedOrders => _unassignedOrders;
  int get orderCount => _orders.where((o) => !o.isViewed).length;
  bool get isLoading => _isLoading;

  Future<void> markAsViewed(int userId, String role) async {
    try {
      final response = await ApiService.markOrdersAsViewed(userId, role);
      if (response['success'] == true) {
        _orders = _orders
            .map(
              (o) => Transaction(
                id: o.id,
                buyerId: o.buyerId,
                sellerId: o.sellerId,
                productId: o.productId,
                quantity: o.quantity,
                totalPrice: o.totalPrice,
                status: o.status,
                date: o.date,
                productName: o.productName,
                partnerName: o.partnerName,
                unit: o.unit,
                deliveryStatus: o.deliveryStatus,
                isViewed: true,
                transporterId: o.transporterId,
                productRegion: o.productRegion,
                productZone: o.productZone,
                partnerPhone: o.partnerPhone,
                sellerZone: o.sellerZone,
                buyerRegion: o.buyerRegion,
                buyerZone: o.buyerZone,
                buyerWereda: o.buyerWereda,
                buyerName: o.buyerName,
                buyerPhone: o.buyerPhone,
                paymentScreenshot: o.paymentScreenshot,
              ),
            )
            .toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error marking orders as viewed: $e");
    }
  }

  Future<void> fetchUnassignedOrders({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      final response = await ApiService.getUnassignedOrders();
      if (response['success'] == true) {
        final List<dynamic> data = response['data'];
        _unassignedOrders = data.map((json) {
          return Transaction.fromJson(json, 0); 
        }).toList();
      }
    } catch (e) {
      debugPrint("Error fetching unassigned orders: $e");
    } finally {
      if (!silent) {
        _isLoading = false;
      }
      notifyListeners();
    }
  }

  Future<void> fetchOrders(int userId, String role, {bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      final response = await ApiService.getOrders(userId, role);
      if (response['success'] == true) {
        final List<dynamic> data = response['data'];
        _orders = data.map((json) => Transaction.fromJson(json, userId)).toList();
      }
    } catch (e) {
      debugPrint("Error fetching orders: $e");
    } finally {
      if (!silent) {
        _isLoading = false;
      }
      notifyListeners();
    }
  }

  Future<void> fetchAssignedOrders(int userId, {bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      final response = await ApiService.getOrders(userId, 'transporter');
      if (response['success'] == true) {
        final List<dynamic> data = response['data'];
        _orders = data.map((json) => Transaction.fromJson(json, userId)).toList();
      }
    } catch (e) {
      debugPrint("Error fetching assigned orders: $e");
    } finally {
      if (!silent) {
        _isLoading = false;
      }
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> updateDeliveryStatus(int transactionId, String status, {int? transporterId}) async {
    try {
      final response = await ApiService.updateDeliveryStatus(
        transactionId: transactionId,
        status: status,
        transporterId: transporterId,
      );
      if (response['success'] == true) {
        _orders = _orders.map((o) {
          if (o.id == transactionId) {
            return Transaction(
              id: o.id,
              buyerId: o.buyerId,
              sellerId: o.sellerId,
              productId: o.productId,
              quantity: o.quantity,
              totalPrice: o.totalPrice,
              status: o.status,
              date: o.date,
              productName: o.productName,
              partnerName: o.partnerName,
              unit: o.unit,
              deliveryStatus: status,
              isViewed: o.isViewed,
              transporterId: transporterId ?? o.transporterId,
              productRegion: o.productRegion,
              productZone: o.productZone,
              partnerPhone: o.partnerPhone,
              sellerZone: o.sellerZone,
              buyerRegion: o.buyerRegion,
              buyerZone: o.buyerZone,
              buyerWereda: o.buyerWereda,
              buyerName: o.buyerName,
              buyerPhone: o.buyerPhone,
              paymentScreenshot: o.paymentScreenshot,
            );
          }
          return o;
        }).toList();
        notifyListeners();
      }
      return response;
    } catch (e) {
      debugPrint("Error updating delivery status: $e");
      return {'success': false, 'message': e.toString()};
    }
  }
}

