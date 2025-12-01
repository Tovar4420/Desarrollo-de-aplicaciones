import 'package:cloud_firestore/cloud_firestore.dart';

enum ReservationStatus { pendiente, activa, completada, cancelada }

class ConsumableUsage {
  final String consumableId;
  final String name;
  final double quantity;
  final String unit;
  final double unitCost;

  ConsumableUsage({
    required this.consumableId,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.unitCost,
  });

  factory ConsumableUsage.fromMap(Map<String, dynamic> map) {
    return ConsumableUsage(
      consumableId: map['consumableId'] ?? '',
      name: map['name'] ?? '',
      quantity: (map['quantity'] ?? 0).toDouble(),
      unit: map['unit'] ?? '',
      unitCost: (map['unitCost'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'consumableId': consumableId,
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'unitCost': unitCost,
    };
  }

  double get totalCost => quantity * unitCost;
}

class Reservation {
  final String id;
  final String machineId;
  final String machineName;
  final String userId;
  final String userName;
  final String projectName;
  final String projectDescription;
  final double estimatedHours;
  final double? actualHours;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final ReservationStatus status;
  final List<ConsumableUsage> consumablesUsed;
  final double totalCost;
  final String? notes;
  final DateTime createdAt;

  Reservation({
    required this.id,
    required this.machineId,
    required this.machineName,
    required this.userId,
    required this.userName,
    required this.projectName,
    required this.projectDescription,
    required this.estimatedHours,
    this.actualHours,
    required this.startDate,
    required this.endDate,
    this.checkInTime,
    this.checkOutTime,
    required this.status,
    required this.consumablesUsed,
    this.totalCost = 0,
    this.notes,
    required this.createdAt,
  });

  factory Reservation.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Reservation(
      id: doc.id,
      machineId: data['machineId'] ?? '',
      machineName: data['machineName'] ?? '',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      projectName: data['projectName'] ?? '',
      projectDescription: data['projectDescription'] ?? '',
      estimatedHours: (data['estimatedHours'] ?? 0).toDouble(),
      actualHours: data['actualHours']?.toDouble(),
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
      checkInTime: (data['checkInTime'] as Timestamp?)?.toDate(),
      checkOutTime: (data['checkOutTime'] as Timestamp?)?.toDate(),
      status: ReservationStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => ReservationStatus.pendiente,
      ),
      consumablesUsed: (data['consumablesUsed'] as List<dynamic>?)
              ?.map((e) => ConsumableUsage.fromMap(e))
              .toList() ?? [],
      totalCost: (data['totalCost'] ?? 0).toDouble(),
      notes: data['notes'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'machineId': machineId,
      'machineName': machineName,
      'userId': userId,
      'userName': userName,
      'projectName': projectName,
      'projectDescription': projectDescription,
      'estimatedHours': estimatedHours,
      'actualHours': actualHours,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'checkInTime': checkInTime != null ? Timestamp.fromDate(checkInTime!) : null,
      'checkOutTime': checkOutTime != null ? Timestamp.fromDate(checkOutTime!) : null,
      'status': status.name,
      'consumablesUsed': consumablesUsed.map((e) => e.toMap()).toList(),
      'totalCost': totalCost,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Reservation copyWith({
    String? id,
    String? machineId,
    String? machineName,
    String? userId,
    String? userName,
    String? projectName,
    String? projectDescription,
    double? estimatedHours,
    double? actualHours,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? checkInTime,
    DateTime? checkOutTime,
    ReservationStatus? status,
    List<ConsumableUsage>? consumablesUsed,
    double? totalCost,
    String? notes,
    DateTime? createdAt,
  }) {
    return Reservation(
      id: id ?? this.id,
      machineId: machineId ?? this.machineId,
      machineName: machineName ?? this.machineName,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      projectName: projectName ?? this.projectName,
      projectDescription: projectDescription ?? this.projectDescription,
      estimatedHours: estimatedHours ?? this.estimatedHours,
      actualHours: actualHours ?? this.actualHours,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      checkInTime: checkInTime ?? this.checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
      status: status ?? this.status,
      consumablesUsed: consumablesUsed ?? this.consumablesUsed,
      totalCost: totalCost ?? this.totalCost,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get statusDisplayName {
    switch (status) {
      case ReservationStatus.pendiente:
        return 'Pendiente';
      case ReservationStatus.activa:
        return 'Activa';
      case ReservationStatus.completada:
        return 'Completada';
      case ReservationStatus.cancelada:
        return 'Cancelada';
    }
  }

  bool get canCheckIn => status == ReservationStatus.pendiente;
  bool get canCheckOut => status == ReservationStatus.activa;
  bool get isActive => status == ReservationStatus.activa;
  
  double get consumablesCost => consumablesUsed.fold(0, (sum, c) => sum + c.totalCost);
}
