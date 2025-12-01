import 'package:cloud_firestore/cloud_firestore.dart';

enum ConsumableCategory { tinta, placa, papel, toner, otro }

class Consumable {
  final String id;
  final String name;
  final String description;
  final ConsumableCategory category;
  final String unit;
  final double currentStock;
  final double minimumStock;
  final double unitCost;
  final List<String> compatibleMachines;
  final String? supplier;
  final DateTime lastRestockDate;
  final DateTime createdAt;

  Consumable({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.unit,
    required this.currentStock,
    required this.minimumStock,
    required this.unitCost,
    required this.compatibleMachines,
    this.supplier,
    required this.lastRestockDate,
    required this.createdAt,
  });

  factory Consumable.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Consumable(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      category: ConsumableCategory.values.firstWhere(
        (e) => e.name == data['category'],
        orElse: () => ConsumableCategory.otro,
      ),
      unit: data['unit'] ?? 'unidad',
      currentStock: (data['currentStock'] ?? 0).toDouble(),
      minimumStock: (data['minimumStock'] ?? 0).toDouble(),
      unitCost: (data['unitCost'] ?? 0).toDouble(),
      compatibleMachines: List<String>.from(data['compatibleMachines'] ?? []),
      supplier: data['supplier'],
      lastRestockDate: (data['lastRestockDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'category': category.name,
      'unit': unit,
      'currentStock': currentStock,
      'minimumStock': minimumStock,
      'unitCost': unitCost,
      'compatibleMachines': compatibleMachines,
      'supplier': supplier,
      'lastRestockDate': Timestamp.fromDate(lastRestockDate),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Consumable copyWith({
    String? id,
    String? name,
    String? description,
    ConsumableCategory? category,
    String? unit,
    double? currentStock,
    double? minimumStock,
    double? unitCost,
    List<String>? compatibleMachines,
    String? supplier,
    DateTime? lastRestockDate,
    DateTime? createdAt,
  }) {
    return Consumable(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      unit: unit ?? this.unit,
      currentStock: currentStock ?? this.currentStock,
      minimumStock: minimumStock ?? this.minimumStock,
      unitCost: unitCost ?? this.unitCost,
      compatibleMachines: compatibleMachines ?? this.compatibleMachines,
      supplier: supplier ?? this.supplier,
      lastRestockDate: lastRestockDate ?? this.lastRestockDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get categoryDisplayName {
    switch (category) {
      case ConsumableCategory.tinta:
        return 'Tinta';
      case ConsumableCategory.placa:
        return 'Placa';
      case ConsumableCategory.papel:
        return 'Papel';
      case ConsumableCategory.toner:
        return 'Tóner';
      case ConsumableCategory.otro:
        return 'Otro';
    }
  }

  bool get isLowStock => currentStock <= minimumStock;
  bool get isOutOfStock => currentStock <= 0;
  double get stockPercentage => minimumStock > 0 ? (currentStock / (minimumStock * 2)).clamp(0.0, 1.0) : 1.0;
}
