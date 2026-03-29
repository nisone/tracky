class Customer {
  final int? id;
  final String name;
  final String phone;
  final String deviceType;
  final String? deviceModel;
  final String? address;
  final String? notes;
  final String qrCode;
  final DateTime createdAt;
  final DateTime updatedAt;

  Customer({
    this.id,
    required this.name,
    required this.phone,
    required this.deviceType,
    this.deviceModel,
    this.address,
    this.notes,
    required this.qrCode,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'phone': phone,
      'device_type': deviceType,
      'device_model': deviceModel,
      'address': address,
      'notes': notes,
      'qr_code': qrCode,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      id: map['id'] as int?,
      name: map['name'] as String,
      phone: map['phone'] as String,
      deviceType: map['device_type'] as String,
      deviceModel: map['device_model'] as String?,
      address: map['address'] as String?,
      notes: map['notes'] as String?,
      qrCode: map['qr_code'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Customer copyWith({
    int? id,
    String? name,
    String? phone,
    String? deviceType,
    String? deviceModel,
    String? address,
    String? notes,
    String? qrCode,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      deviceType: deviceType ?? this.deviceType,
      deviceModel: deviceModel ?? this.deviceModel,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      qrCode: qrCode ?? this.qrCode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
