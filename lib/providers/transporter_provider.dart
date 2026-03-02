import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class TransporterProvider with ChangeNotifier {
  List<User> _transporters = [];
  bool _isLoading = false;

  List<User> get transporters => _transporters;
  bool get isLoading => _isLoading;

  Future<void> fetchTransporters({String? region, String? zone}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.getTransporters(
        region: region,
        zone: zone,
      );
      if (response['success'] == true) {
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
}
