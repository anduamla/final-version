enum UserRole { farmer, trader, consumer, transporter, admin }

class User {
  final int id;
  final String fullName;
  final String phoneNumber;
  final String? email;
  final UserRole role;
  final String status; // 'pending', 'approved', 'rejected'
  final String? region;
  final String? zone;
  final String? carPlateNumber;
  final String? digitalIdPath;
  final String? licensePath;

  User({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    this.email,
    required this.role,
    required this.status,
    this.region,
    this.zone,
    this.carPlateNumber,
    this.digitalIdPath,
    this.licensePath,
  });

  bool get isApproved => status == 'approved';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: int.tryParse(json['id'].toString()) ?? 0,
      fullName: json['full_name'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      email: json['email'],
      role: _parseRole(json['role']),
      status: json['status'] ?? 'pending',
      region: json['region'],
      zone: json['zone'],
      carPlateNumber: json['car_plate_number'],
      digitalIdPath: json['digital_id_path'],
      licensePath: json['license_path'],
    );
  }

  static UserRole _parseRole(String? role) {
    switch (role?.toLowerCase()) {
      case 'farmer':
        return UserRole.farmer;
      case 'trader':
        return UserRole.trader;
      case 'transporter':
        return UserRole.transporter;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.consumer;
    }
  }
}
