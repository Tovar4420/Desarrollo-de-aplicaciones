import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { cliente, tecnico, gestor, admin }

class UserModel {
  final String id;
  final String email;
  final String name;
  final String phone;
  final UserRole role;
  final String? company;
  final DateTime createdAt;
  final bool isActive;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.phone,
    required this.role,
    this.company,
    required this.createdAt,
    this.isActive = true,
  });

  // Permisos basados en rol
  bool get isEmployee => role == UserRole.tecnico || role == UserRole.gestor || role == UserRole.admin;
  bool get canManageMachines => role == UserRole.gestor || role == UserRole.admin;
  bool get canManageStock => role == UserRole.tecnico || role == UserRole.admin;
  bool get canBlockMachines => role == UserRole.admin;
  bool get canViewReports => role == UserRole.gestor || role == UserRole.admin;

  String get roleDisplayName {
    switch (role) {
      case UserRole.cliente:
        return 'Cliente';
      case UserRole.tecnico:
        return 'Técnico';
      case UserRole.gestor:
        return 'Gestor';
      case UserRole.admin:
        return 'Administrador';
    }
  }

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      role: _parseRole(data['role']),
      company: data['company'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: data['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'name': name,
      'phone': phone,
      'role': role.name,
      'company': company ?? '',
      'createdAt': Timestamp.fromDate(createdAt),
      'isActive': isActive,
    };
  }

  static UserRole _parseRole(String? roleStr) {
    switch (roleStr) {
      case 'tecnico':
        return UserRole.tecnico;
      case 'gestor':
        return UserRole.gestor;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.cliente;
    }
  }

  UserModel copyWith({
    String? name,
    String? phone,
    String? company,
    UserRole? role,
    bool? isActive,
  }) {
    return UserModel(
      id: id,
      email: email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      company: company ?? this.company,
      createdAt: createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}
