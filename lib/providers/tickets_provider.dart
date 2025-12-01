import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'package:printloan/models/ticket_model.dart';
import 'package:printloan/utils/constants.dart';

class TicketsProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  List<Ticket> _tickets = [];
  List<Ticket> _userTickets = [];
  bool _isLoading = false;
  String? _error;

  List<Ticket> get tickets => _tickets;
  List<Ticket> get userTickets => _userTickets;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Ticket> get openTickets =>
      _tickets.where((t) => t.isOpen).toList();

  List<Ticket> get criticalTickets =>
      _tickets.where((t) => t.priority == TicketPriority.critica && t.isOpen).toList();

  Future<void> loadAllTickets() async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection(AppConstants.ticketsCollection)
          .orderBy('createdAt', descending: true)
          .get();

      _tickets = snapshot.docs.map((doc) => Ticket.fromFirestore(doc)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUserTickets(String userId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection(AppConstants.ticketsCollection)
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      _userTickets =
          snapshot.docs.map((doc) => Ticket.fromFirestore(doc)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Stream<List<Ticket>> streamTickets() {
    return _firestore
        .collection(AppConstants.ticketsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Ticket.fromFirestore(doc)).toList());
  }

  Stream<List<Ticket>> streamMachineTickets(String machineId) {
    return _firestore
        .collection(AppConstants.ticketsCollection)
        .where('machineId', isEqualTo: machineId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Ticket.fromFirestore(doc)).toList());
  }

  Future<bool> createTicket({
    required String machineId,
    required String machineName,
    required String userId,
    required String userName,
    required String title,
    required String description,
    required TicketType type,
    required TicketPriority priority,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final ticket = Ticket(
        id: '',
        machineId: machineId,
        machineName: machineName,
        userId: userId,
        userName: userName,
        title: title,
        description: description,
        type: type,
        priority: priority,
        status: TicketStatus.abierto,
        createdAt: DateTime.now(),
        comments: [],
      );

      await _firestore
          .collection(AppConstants.ticketsCollection)
          .add(ticket.toFirestore());

      await loadUserTickets(userId);
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTicketStatus(String ticketId, TicketStatus status) async {
    try {
      final updates = <String, dynamic>{'status': status.name};
      
      if (status == TicketStatus.resuelto || status == TicketStatus.cerrado) {
        updates['resolvedAt'] = Timestamp.fromDate(DateTime.now());
      }

      await _firestore
          .collection(AppConstants.ticketsCollection)
          .doc(ticketId)
          .update(updates);

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> assignTicket(String ticketId, String technicianId, String technicianName) async {
    try {
      await _firestore
          .collection(AppConstants.ticketsCollection)
          .doc(ticketId)
          .update({
        'assignedTo': technicianId,
        'assignedToName': technicianName,
        'status': TicketStatus.enProgreso.name,
      });

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> addComment({
    required String ticketId,
    required String userId,
    required String userName,
    required String content,
  }) async {
    try {
      final comment = TicketComment(
        id: _uuid.v4(),
        userId: userId,
        userName: userName,
        content: content,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection(AppConstants.ticketsCollection)
          .doc(ticketId)
          .update({
        'comments': FieldValue.arrayUnion([comment.toMap()]),
      });

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> resolveTicket(String ticketId, String resolution) async {
    try {
      await _firestore
          .collection(AppConstants.ticketsCollection)
          .doc(ticketId)
          .update({
        'status': TicketStatus.resuelto.name,
        'resolution': resolution,
        'resolvedAt': Timestamp.fromDate(DateTime.now()),
      });

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
