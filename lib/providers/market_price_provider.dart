import 'package:flutter/material.dart';
import 'package:mobile_app/network/api_service.dart';
import 'dart:async';

class MarketPrice {
  final int id;
  final String nameEn;
  final String nameAm;
  final String regionEn;
  final String regionAm;
  final String zoneEn;
  final String zoneAm;
  final String priceEn;
  final String priceAm;
  final DateTime? createdAt;

  MarketPrice({
    required this.id,
    required this.nameEn,
    required this.nameAm,
    required this.regionEn,
    required this.regionAm,
    required this.zoneEn,
    required this.zoneAm,
    required this.priceEn,
    required this.priceAm,
    this.createdAt,
  });

  factory MarketPrice.fromJson(Map<String, dynamic> json) {
    return MarketPrice(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      nameEn: json['name_en'] ?? '',
      nameAm: json['name_am'] ?? '',
      regionEn: json['region_en'] ?? '',
      regionAm: json['region_am'] ?? '',
      zoneEn: json['zone_en'] ?? '',
      zoneAm: json['zone_am'] ?? '',
      priceEn: json['price_en'] ?? '',
      priceAm: json['price_am'] ?? '',
      createdAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name_en': nameEn,
      'name_am': nameAm,
      'region_en': regionEn,
      'region_am': regionAm,
      'zone_en': zoneEn,
      'zone_am': zoneAm,
      'price_en': priceEn,
      'price_am': priceAm,
    };
  }
}

class MarketPriceProvider with ChangeNotifier {
  List<MarketPrice> _prices = [];
  bool _isLoading = false;
  Timer? _refreshTimer;

  MarketPriceProvider() {
    _startAutoRefresh();
  }

  void _startAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      fetchPrices(isSilent: true);
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  List<MarketPrice> get prices => _prices;
  bool get isLoading => _isLoading;

  Future<void> fetchPrices({bool isSilent = false}) async {
    if (!isSilent) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      final response = await ApiService.getMarketPrices();
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        final newPrices = data.map((json) => MarketPrice.fromJson(json)).toList();
        
        // Only notify if data actually changed or if it's not a silent refresh
        if (!isSilent || _prices.length != newPrices.length) {
          _prices = newPrices;
          notifyListeners();
        } else {
          // Deep compare could be done here, but length is a good enough heuristic for now
          // Or just update anyway if silent
          _prices = newPrices;
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint("Error fetching market prices: $e");
    } finally {
      if (!isSilent) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<Map<String, dynamic>> postPrices(List<MarketPrice> newPrices) async {
    _isLoading = true;
    notifyListeners();

    try {
      final List<Map<String, dynamic>> data = newPrices
          .map((p) => p.toJson())
          .toList();
      final response = await ApiService.postMarketPrices(data);
      if (response['success'] == true) {
        await fetchPrices(); // Refresh list after posting
      }
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> deletePrice(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.deleteMarketPrice(id);
      if (response['success'] == true) {
        await fetchPrices(); // Refresh list
      }
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

