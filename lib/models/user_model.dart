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
  final String? wereda;
  final String? carPlateNumber;
  final String? digitalIdPath;
  final String? licensePath;
  final String? rejectionReason;
  final String? bankName;
  final String? accountNumber;

  User({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    this.email,
    required this.role,
    required this.status,
    this.region,
    this.zone,
    this.wereda,
    this.carPlateNumber,
    this.digitalIdPath,
    this.licensePath,
    this.rejectionReason,
    this.bankName,
    this.accountNumber,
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
      wereda: json['wereda'],
      carPlateNumber: json['car_plate_number'],
      digitalIdPath: json['digital_id_path'],
      licensePath: json['license_path'],
      rejectionReason: json['rejection_reason'],
      bankName: json['bank_name'],
      accountNumber: json['account_number'],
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
  User copyWith({
    String? fullName,
    String? phoneNumber,
    String? email,
    String? region,
    String? zone,
    String? wereda,
    String? carPlateNumber,
    String? digitalIdPath,
    String? licensePath,
    String? bankName,
    String? accountNumber,
  }) {
    return User(
      id: id,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      role: role,
      status: status,
      region: region ?? this.region,
      zone: zone ?? this.zone,
      wereda: wereda ?? this.wereda,
      carPlateNumber: carPlateNumber ?? this.carPlateNumber,
      digitalIdPath: digitalIdPath ?? this.digitalIdPath,
      licensePath: licensePath ?? this.licensePath,
      rejectionReason: rejectionReason,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
    );
  }
}
