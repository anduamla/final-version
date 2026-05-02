import 'package:mobile_app/models/user_model.dart';

enum ProductStatus { available, soldOut, hidden }

class Product {
  final int id;
  final int userId;
  final String name;
  final String category;
  final double price;
  final double quantity;
  final String unit;
  final String? description;
  final String? imagePath;
  final String? region;
  final String? zone;
  final ProductStatus status;
  final DateTime createdAt;
  final User? owner;
  final int likesCount;
  final int commentsCount;
  final bool isLiked;

  Product({
    required this.id,
    required this.userId,
    required this.name,
    required this.category,
    required this.price,
    required this.quantity,
    this.unit = 'kg',
    this.description,
    this.imagePath,
    this.region,
    this.zone,
    this.status = ProductStatus.available,
    required this.createdAt,
    this.owner,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.isLiked = false,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: int.tryParse(json['id'].toString()) ?? 0,
      userId: int.tryParse(json['user_id'].toString()) ?? 0,
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      quantity: double.tryParse(json['quantity'].toString()) ?? 0.0,
      unit: json['unit'] ?? 'kg',
      description: json['description'],
      imagePath: json['image_path'],
      region: json['region'],
      zone: json['zone'],
      status: _parseStatus(json['status']),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      owner: json['owner'] != null ? User.fromJson(json['owner']) : null,
      likesCount: int.tryParse(json['likes_count'].toString()) ?? 0,
      commentsCount: int.tryParse(json['comments_count'].toString()) ?? 0,
      isLiked: json['is_liked'] == 1 || json['is_liked'] == true,
    );
  }

  static ProductStatus _parseStatus(String? status) {
    switch (status) {
      case 'sold_out':
        return ProductStatus.soldOut;
      case 'hidden':
        return ProductStatus.hidden;
      default:
        return ProductStatus.available;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'category': category,
      'price': price,
      'quantity': quantity,
      'unit': unit,
      'description': description,
      'image_path': imagePath,
      'region': region,
      'zone': zone,
      'status': status.name,
      'likes_count': likesCount,
      'comments_count': commentsCount,
      'is_liked': isLiked,
    };
  }
}

