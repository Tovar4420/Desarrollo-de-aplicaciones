import 'package:cloud_firestore/cloud_firestore.dart';

enum TicketStatus { abierto, enProgreso, resuelto, cerrado }
enum TicketPriority { baja, media, alta, critica }
enum TicketType { fallo, mantenimiento, consulta, otro }

class Ticket {
  final String id;
  final String machineId;
  final String machineName;
  final String userId;
  final String userName;
  final String title;
  final String description;
  final TicketType type;
  final TicketPriority priority;
  final TicketStatus status;
  final String? assignedTo;
  final String? assignedToName;
  final String? resolution;
  final DateTime createdAt;
  final DateTime? resolvedAt;
  final List<TicketComment> comments;

  Ticket({
    required this.id,
    required this.machineId,
    required this.machineName,
    required this.userId,
    required this.userName,
    required this.title,
    required this.description,
    required this.type,
    required this.priority,
    required this.status,
    this.assignedTo,
    this.assignedToName,
    this.resolution,
    required this.createdAt,
    this.resolvedAt,
    required this.comments,
  });

  factory Ticket.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Ticket(
      id: doc.id,
      machineId: data['machineId'] ?? '',
      machineName: data['machineName'] ?? '',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      type: TicketType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => TicketType.otro,
      ),
      priority: TicketPriority.values.firstWhere(
        (e) => e.name == data['priority'],
        orElse: () => TicketPriority.media,
      ),
      status: TicketStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => TicketStatus.abierto,
      ),
      assignedTo: data['assignedTo'],
      assignedToName: data['assignedToName'],
      resolution: data['resolution'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      resolvedAt: (data['resolvedAt'] as Timestamp?)?.toDate(),
      comments: (data['comments'] as List<dynamic>?)
              ?.map((e) => TicketComment.fromMap(e))
              .toList() ?? [],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'machineId': machineId,
      'machineName': machineName,
      'userId': userId,
      'userName': userName,
      'title': title,
      'description': description,
      'type': type.name,
      'priority': priority.name,
      'status': status.name,
      'assignedTo': assignedTo,
      'assignedToName': assignedToName,
      'resolution': resolution,
      'createdAt': Timestamp.fromDate(createdAt),
      'resolvedAt': resolvedAt != null ? Timestamp.fromDate(resolvedAt!) : null,
      'comments': comments.map((e) => e.toMap()).toList(),
    };
  }

  Ticket copyWith({
    String? id,
    String? machineId,
    String? machineName,
    String? userId,
    String? userName,
    String? title,
    String? description,
    TicketType? type,
    TicketPriority? priority,
    TicketStatus? status,
    String? assignedTo,
    String? assignedToName,
    String? resolution,
    DateTime? createdAt,
    DateTime? resolvedAt,
    List<TicketComment>? comments,
  }) {
    return Ticket(
      id: id ?? this.id,
      machineId: machineId ?? this.machineId,
      machineName: machineName ?? this.machineName,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      assignedTo: assignedTo ?? this.assignedTo,
      assignedToName: assignedToName ?? this.assignedToName,
      resolution: resolution ?? this.resolution,
      createdAt: createdAt ?? this.createdAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      comments: comments ?? this.comments,
    );
  }

  String get statusDisplayName {
    switch (status) {
      case TicketStatus.abierto:
        return 'Abierto';
      case TicketStatus.enProgreso:
        return 'En Progreso';
      case TicketStatus.resuelto:
        return 'Resuelto';
      case TicketStatus.cerrado:
        return 'Cerrado';
    }
  }

  String get priorityDisplayName {
    switch (priority) {
      case TicketPriority.baja:
        return 'Baja';
      case TicketPriority.media:
        return 'Media';
      case TicketPriority.alta:
        return 'Alta';
      case TicketPriority.critica:
        return 'Crítica';
    }
  }

  String get typeDisplayName {
    switch (type) {
      case TicketType.fallo:
        return 'Fallo';
      case TicketType.mantenimiento:
        return 'Mantenimiento';
      case TicketType.consulta:
        return 'Consulta';
      case TicketType.otro:
        return 'Otro';
    }
  }

  bool get isOpen => status == TicketStatus.abierto || status == TicketStatus.enProgreso;
}

class TicketComment {
  final String id;
  final String userId;
  final String userName;
  final String content;
  final DateTime createdAt;

  TicketComment({
    required this.id,
    required this.userId,
    required this.userName,
    required this.content,
    required this.createdAt,
  });

  factory TicketComment.fromMap(Map<String, dynamic> map) {
    return TicketComment(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      content: map['content'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
