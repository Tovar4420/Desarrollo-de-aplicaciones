import 'package:cloud_firestore/cloud_firestore.dart';

enum MaintenanceStatus { programado, enProgreso, completado, cancelado }
enum MaintenanceType { preventivo, correctivo, emergencia }

class Maintenance {
  final String id;
  final String machineId;
  final String machineName;
  final MaintenanceType type;
  final MaintenanceStatus status;
  final String description;
  final String? technicianId;
  final String? technicianName;
  final DateTime scheduledDate;
  final DateTime? startDate;
  final DateTime? completedDate;
  final double estimatedHours;
  final double? actualHours;
  final double hoursAtMaintenance;
  final List<String> partsReplaced;
  final String? notes;
  final double? cost;
  final DateTime createdAt;

  Maintenance({
    required this.id,
    required this.machineId,
    required this.machineName,
    required this.type,
    required this.status,
    required this.description,
    this.technicianId,
    this.technicianName,
    required this.scheduledDate,
    this.startDate,
    this.completedDate,
    required this.estimatedHours,
    this.actualHours,
    required this.hoursAtMaintenance,
    required this.partsReplaced,
    this.notes,
    this.cost,
    required this.createdAt,
  });

  factory Maintenance.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Maintenance(
      id: doc.id,
      machineId: data['machineId'] ?? '',
      machineName: data['machineName'] ?? '',
      type: MaintenanceType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => MaintenanceType.preventivo,
      ),
      status: MaintenanceStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => MaintenanceStatus.programado,
      ),
      description: data['description'] ?? '',
      technicianId: data['technicianId'],
      technicianName: data['technicianName'],
      scheduledDate: (data['scheduledDate'] as Timestamp).toDate(),
      startDate: (data['startDate'] as Timestamp?)?.toDate(),
      completedDate: (data['completedDate'] as Timestamp?)?.toDate(),
      estimatedHours: (data['estimatedHours'] ?? 0).toDouble(),
      actualHours: data['actualHours']?.toDouble(),
      hoursAtMaintenance: (data['hoursAtMaintenance'] ?? 0).toDouble(),
      partsReplaced: List<String>.from(data['partsReplaced'] ?? []),
      notes: data['notes'],
      cost: data['cost']?.toDouble(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'machineId': machineId,
      'machineName': machineName,
      'type': type.name,
      'status': status.name,
      'description': description,
      'technicianId': technicianId,
      'technicianName': technicianName,
      'scheduledDate': Timestamp.fromDate(scheduledDate),
      'startDate': startDate != null ? Timestamp.fromDate(startDate!) : null,
      'completedDate': completedDate != null ? Timestamp.fromDate(completedDate!) : null,
      'estimatedHours': estimatedHours,
      'actualHours': actualHours,
      'hoursAtMaintenance': hoursAtMaintenance,
      'partsReplaced': partsReplaced,
      'notes': notes,
      'cost': cost,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Maintenance copyWith({
    String? id,
    String? machineId,
    String? machineName,
    MaintenanceType? type,
    MaintenanceStatus? status,
    String? description,
    String? technicianId,
    String? technicianName,
    DateTime? scheduledDate,
    DateTime? startDate,
    DateTime? completedDate,
    double? estimatedHours,
    double? actualHours,
    double? hoursAtMaintenance,
    List<String>? partsReplaced,
    String? notes,
    double? cost,
    DateTime? createdAt,
  }) {
    return Maintenance(
      id: id ?? this.id,
      machineId: machineId ?? this.machineId,
      machineName: machineName ?? this.machineName,
      type: type ?? this.type,
      status: status ?? this.status,
      description: description ?? this.description,
      technicianId: technicianId ?? this.technicianId,
      technicianName: technicianName ?? this.technicianName,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      startDate: startDate ?? this.startDate,
      completedDate: completedDate ?? this.completedDate,
      estimatedHours: estimatedHours ?? this.estimatedHours,
      actualHours: actualHours ?? this.actualHours,
      hoursAtMaintenance: hoursAtMaintenance ?? this.hoursAtMaintenance,
      partsReplaced: partsReplaced ?? this.partsReplaced,
      notes: notes ?? this.notes,
      cost: cost ?? this.cost,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get statusDisplayName {
    switch (status) {
      case MaintenanceStatus.programado:
        return 'Programado';
      case MaintenanceStatus.enProgreso:
        return 'En Progreso';
      case MaintenanceStatus.completado:
        return 'Completado';
      case MaintenanceStatus.cancelado:
        return 'Cancelado';
    }
  }

  String get typeDisplayName {
    switch (type) {
      case MaintenanceType.preventivo:
        return 'Preventivo';
      case MaintenanceType.correctivo:
        return 'Correctivo';
      case MaintenanceType.emergencia:
        return 'Emergencia';
    }
  }

  bool get isPending => status == MaintenanceStatus.programado;
  bool get isInProgress => status == MaintenanceStatus.enProgreso;
  bool get isCompleted => status == MaintenanceStatus.completado;
}
