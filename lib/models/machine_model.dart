import 'package:cloud_firestore/cloud_firestore.dart';

enum MachineStatus { disponible, reservada, enUso, mantenimiento, bloqueada }
enum MachineType { impresora, tipografia, plotter, cortadora, grabadora }

class Machine {
  final String id;
  final String name;
  final String description;
  final MachineType type;
  final String model;
  final String serialNumber;
  final MachineStatus status;
  final double hourlyRate;
  final double totalHoursUsed;
  final double hoursUntilMaintenance;
  final double maintenanceIntervalHours;
  final List<String> requiredConsumables;
  final String? imageUrl;
  final String? location;
  final DateTime lastMaintenanceDate;
  final DateTime createdAt;
  final bool isBlocked;
  final String? blockReason;

  Machine({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.model,
    required this.serialNumber,
    required this.status,
    required this.hourlyRate,
    this.totalHoursUsed = 0,
    this.hoursUntilMaintenance = 100,
    this.maintenanceIntervalHours = 100,
    required this.requiredConsumables,
    this.imageUrl,
    this.location,
    required this.lastMaintenanceDate,
    required this.createdAt,
    this.isBlocked = false,
    this.blockReason,
  });

  factory Machine.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Machine(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      type: MachineType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => MachineType.impresora,
      ),
      model: data['model'] ?? '',
      serialNumber: data['serialNumber'] ?? '',
      status: MachineStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => MachineStatus.disponible,
      ),
      hourlyRate: (data['hourlyRate'] ?? 0).toDouble(),
      totalHoursUsed: (data['totalHoursUsed'] ?? 0).toDouble(),
      hoursUntilMaintenance: (data['hoursUntilMaintenance'] ?? 100).toDouble(),
      maintenanceIntervalHours: (data['maintenanceIntervalHours'] ?? 100).toDouble(),
      requiredConsumables: List<String>.from(data['requiredConsumables'] ?? []),
      imageUrl: data['imageUrl'],
      location: data['location'],
      lastMaintenanceDate: (data['lastMaintenanceDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isBlocked: data['isBlocked'] ?? false,
      blockReason: data['blockReason'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'type': type.name,
      'model': model,
      'serialNumber': serialNumber,
      'status': status.name,
      'hourlyRate': hourlyRate,
      'totalHoursUsed': totalHoursUsed,
      'hoursUntilMaintenance': hoursUntilMaintenance,
      'maintenanceIntervalHours': maintenanceIntervalHours,
      'requiredConsumables': requiredConsumables,
      'imageUrl': imageUrl,
      'location': location,
      'lastMaintenanceDate': Timestamp.fromDate(lastMaintenanceDate),
      'createdAt': Timestamp.fromDate(createdAt),
      'isBlocked': isBlocked,
      'blockReason': blockReason,
    };
  }

  Machine copyWith({
    String? id,
    String? name,
    String? description,
    MachineType? type,
    String? model,
    String? serialNumber,
    MachineStatus? status,
    double? hourlyRate,
    double? totalHoursUsed,
    double? hoursUntilMaintenance,
    double? maintenanceIntervalHours,
    List<String>? requiredConsumables,
    String? imageUrl,
    String? location,
    DateTime? lastMaintenanceDate,
    DateTime? createdAt,
    bool? isBlocked,
    String? blockReason,
  }) {
    return Machine(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      model: model ?? this.model,
      serialNumber: serialNumber ?? this.serialNumber,
      status: status ?? this.status,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      totalHoursUsed: totalHoursUsed ?? this.totalHoursUsed,
      hoursUntilMaintenance: hoursUntilMaintenance ?? this.hoursUntilMaintenance,
      maintenanceIntervalHours: maintenanceIntervalHours ?? this.maintenanceIntervalHours,
      requiredConsumables: requiredConsumables ?? this.requiredConsumables,
      imageUrl: imageUrl ?? this.imageUrl,
      location: location ?? this.location,
      lastMaintenanceDate: lastMaintenanceDate ?? this.lastMaintenanceDate,
      createdAt: createdAt ?? this.createdAt,
      isBlocked: isBlocked ?? this.isBlocked,
      blockReason: blockReason ?? this.blockReason,
    );
  }

  String get typeDisplayName {
    switch (type) {
      case MachineType.impresora:
        return 'Impresora Industrial';
      case MachineType.tipografia:
        return 'Tipografía';
      case MachineType.plotter:
        return 'Plotter';
      case MachineType.cortadora:
        return 'Cortadora';
      case MachineType.grabadora:
        return 'Grabadora';
    }
  }

  String get statusDisplayName {
    switch (status) {
      case MachineStatus.disponible:
        return 'Disponible';
      case MachineStatus.reservada:
        return 'Reservada';
      case MachineStatus.enUso:
        return 'En Uso';
      case MachineStatus.mantenimiento:
        return 'En Mantenimiento';
      case MachineStatus.bloqueada:
        return 'Bloqueada';
    }
  }

  bool get needsMaintenance => hoursUntilMaintenance <= 10;
  bool get isAvailable => status == MachineStatus.disponible && !isBlocked;
  double get maintenanceProgress => ((maintenanceIntervalHours - hoursUntilMaintenance) / maintenanceIntervalHours).clamp(0.0, 1.0);
}
