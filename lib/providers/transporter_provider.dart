import 'package:flutter/material.dart';
import 'package:mobile_app/models/user_model.dart';
import 'package:mobile_app/network/api_service.dart';

class TransporterProvider with ChangeNotifier {
  List<User> _transporters = [];
  List<dynamic> _nearbyTransporters = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<User> get transporters => _transporters;
  List<dynamic> get nearbyTransporters => _nearbyTransporters;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchTransporters({String? region, String? zone, String? userWereda, String? userZone, String? userRegion}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.getTransporters(
        region: region,
        zone: zone,
        userWereda: userWereda,
        userZone: userZone,
        userRegion: userRegion,
      );
      if (response['status'] == 'success' || response['success'] == true) {
        final List<dynamic> data = response['data'];
        _transporters = data.map((json) => User.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint("Error fetching transporters: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Find transporters in the same region and zone
  Future<void> fetchNearbyTransporters({
    required int requesterId,
    double radius = 50,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.post('transport/find_nearby_transporters.php', {
        'requester_id': requesterId,
      });

      if (response['status'] == 'success') {
        _nearbyTransporters = response['data'];
      } else {
        _errorMessage = response['message'];
      }
    } catch (e) {
      _errorMessage = "Failed to find transporters: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Request transport for a specific product
  Future<Map<String, dynamic>> requestTransport({
    required int productId,
    required String pickupLocation,
    required String dropoffLocation,
    int? transactionId,
    int? transporterId,
    String? productDetails,
    double? weight,
    String? offeredPrice,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.post('transport/request_transport.php', {
        'product_id': productId,
        'transaction_id': transactionId,
        'transporter_id': transporterId,
        'pickup_location': pickupLocation,
        'pickup_lat': 0.0,
        'pickup_long': 0.0,
        'dropoff_location': dropoffLocation,
        'product_details': productDetails,
        'estimated_weight': weight,
        'offered_price': offeredPrice,
      });

      return response;
    } catch (e) {
      return {'status': 'error', 'message': e.toString()};
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

