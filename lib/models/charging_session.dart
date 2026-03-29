import '../utils/constants.dart';

class ChargingSession {
  final int? id;
  final int customerId;
  final DateTime dropOffAt;
  final DateTime? pickUpAt;
  final double? fee;
  final String status;
  final String? notes;
  final DateTime createdAt;

  // Joined fields (not stored, populated from queries)
  final String? customerName;
  final String? customerPhone;
  final String? customerDeviceType;

  ChargingSession({
    this.id,
    required this.customerId,
    required this.dropOffAt,
    this.pickUpAt,
    this.fee,
    this.status = sessionStatusCharging,
    this.notes,
    required this.createdAt,
    this.customerName,
    this.customerPhone,
    this.customerDeviceType,
  });

  bool get isActive => status == sessionStatusCharging;
  bool get isCompleted => status == sessionStatusCompleted;

  Duration? get duration {
    if (pickUpAt == null) return null;
    return pickUpAt!.difference(dropOffAt);
  }

  Duration get elapsedTime {
    final end = pickUpAt ?? DateTime.now();
    return end.difference(dropOffAt);
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'customer_id': customerId,
      'drop_off_at': dropOffAt.toIso8601String(),
      'pick_up_at': pickUpAt?.toIso8601String(),
      'fee': fee,
      'status': status,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ChargingSession.fromMap(Map<String, dynamic> map) {
    return ChargingSession(
      id: map['id'] as int?,
      customerId: map['customer_id'] as int,
      dropOffAt: DateTime.parse(map['drop_off_at'] as String),
      pickUpAt: map['pick_up_at'] != null
          ? DateTime.parse(map['pick_up_at'] as String)
          : null,
      fee: map['fee'] != null ? (map['fee'] as num).toDouble() : null,
      status: map['status'] as String,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      customerName: map['customer_name'] as String?,
      customerPhone: map['customer_phone'] as String?,
      customerDeviceType: map['customer_device_type'] as String?,
    );
  }

  ChargingSession copyWith({
    int? id,
    int? customerId,
    DateTime? dropOffAt,
    DateTime? pickUpAt,
    double? fee,
    String? status,
    String? notes,
    DateTime? createdAt,
  }) {
    return ChargingSession(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      dropOffAt: dropOffAt ?? this.dropOffAt,
      pickUpAt: pickUpAt ?? this.pickUpAt,
      fee: fee ?? this.fee,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
