import 'package:flutter/material.dart';
import 'package:mobile_app/network/api_service.dart';
import 'package:mobile_app/network/location_service.dart';
import 'package:geolocator/geolocator.dart';

class TransportProvider with ChangeNotifier {
  List<dynamic> _nearbyTransporters = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<dynamic> get nearbyTransporters => _nearbyTransporters;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Find transporters near the user's current location
  Future<void> findNearbyTransporters({double radius = 50}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      Position position = await LocationService.getCurrentPosition();
      
      final response = await ApiService.post('transport/find_nearby_transporters.php', {
        'lat': position.latitude,
        'lng': position.longitude,
        'radius': radius,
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
    String? productDetails,
    double? weight,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      Position position = await LocationService.getCurrentPosition();
      // For simplicity, we assume the cleanup address is translated to coordinates elsewhere or we just use current pos for pickup
      
      final response = await ApiService.post('transport/request_transport.php', {
        'product_id': productId,
        'pickup_location': pickupLocation,
        'pickup_lat': position.latitude,
        'pickup_long': position.longitude,
        'dropoff_location': dropoffLocation,
        // In a real app, you'd geocode dropoffLocation too
        'product_details': productDetails,
        'estimated_weight': weight,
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


