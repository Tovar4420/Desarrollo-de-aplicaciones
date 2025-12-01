import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:printloan/models/reservation_model.dart';
import 'package:printloan/models/machine_model.dart';
import 'package:printloan/utils/constants.dart';
import 'package:printloan/utils/date_helpers.dart';

class ReservationsProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Reservation> _reservations = [];
  List<Reservation> _userReservations = [];
  Reservation? _selectedReservation;
  bool _isLoading = false;
  String? _error;

  List<Reservation> get reservations => _reservations;
  List<Reservation> get userReservations => _userReservations;
  Reservation? get selectedReservation => _selectedReservation;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Reservation> get activeReservations =>
      _reservations.where((r) => r.status == ReservationStatus.activa).toList();

  List<Reservation> get pendingReservations =>
      _reservations.where((r) => r.status == ReservationStatus.pendiente).toList();

  Future<void> loadAllReservations() async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection(AppConstants.reservationsCollection)
          .orderBy('createdAt', descending: true)
          .get();

      _reservations =
          snapshot.docs.map((doc) => Reservation.fromFirestore(doc)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUserReservations(String userId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection(AppConstants.reservationsCollection)
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      _userReservations =
          snapshot.docs.map((doc) => Reservation.fromFirestore(doc)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Stream<List<Reservation>> streamUserReservations(String userId) {
    return _firestore
        .collection(AppConstants.reservationsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Reservation.fromFirestore(doc)).toList());
  }

  Stream<List<Reservation>> streamMachineReservations(String machineId) {
    return _firestore
        .collection(AppConstants.reservationsCollection)
        .where('machineId', isEqualTo: machineId)
        .orderBy('startDate', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Reservation.fromFirestore(doc)).toList());
  }

  Future<bool> createReservation({
    required String machineId,
    required String machineName,
    required String userId,
    required String userName,
    required String projectName,
    required String projectDescription,
    required double estimatedHours,
    required DateTime startDate,
    required DateTime endDate,
    String? notes,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final reservation = Reservation(
        id: '',
        machineId: machineId,
        machineName: machineName,
        userId: userId,
        userName: userName,
        projectName: projectName,
        projectDescription: projectDescription,
        estimatedHours: estimatedHours,
        startDate: startDate,
        endDate: endDate,
        status: ReservationStatus.pendiente,
        consumablesUsed: [],
        notes: notes,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection(AppConstants.reservationsCollection)
          .add(reservation.toFirestore());

      // Update machine status
      await _firestore
          .collection(AppConstants.machinesCollection)
          .doc(machineId)
          .update({'status': MachineStatus.reservada.name});

      await loadUserReservations(userId);
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> checkIn(String reservationId) async {
    try {
      final now = DateTime.now();

      await _firestore
          .collection(AppConstants.reservationsCollection)
          .doc(reservationId)
          .update({
        'status': ReservationStatus.activa.name,
        'checkInTime': Timestamp.fromDate(now),
      });

      // Get reservation to update machine
      final doc = await _firestore
          .collection(AppConstants.reservationsCollection)
          .doc(reservationId)
          .get();
      
      if (doc.exists) {
        final reservation = Reservation.fromFirestore(doc);
        await _firestore
            .collection(AppConstants.machinesCollection)
            .doc(reservation.machineId)
            .update({'status': MachineStatus.enUso.name});
      }

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> checkOut({
    required String reservationId,
    required List<ConsumableUsage> consumablesUsed,
    required double hourlyRate,
  }) async {
    try {
      final now = DateTime.now();

      // Get reservation
      final doc = await _firestore
          .collection(AppConstants.reservationsCollection)
          .doc(reservationId)
          .get();

      if (!doc.exists) return false;

      final reservation = Reservation.fromFirestore(doc);
      final checkInTime = reservation.checkInTime ?? now;
      final actualHours = DateHelpers.calculateHoursDifference(checkInTime, now);
      final machineCost = actualHours * hourlyRate;
      final consumablesCost =
          consumablesUsed.fold(0.0, (sum, c) => sum + c.totalCost);
      final totalCost = machineCost + consumablesCost;

      await _firestore
          .collection(AppConstants.reservationsCollection)
          .doc(reservationId)
          .update({
        'status': ReservationStatus.completada.name,
        'checkOutTime': Timestamp.fromDate(now),
        'actualHours': actualHours,
        'consumablesUsed': consumablesUsed.map((c) => c.toMap()).toList(),
        'totalCost': totalCost,
      });

      // Update machine status and hours
      await _firestore
          .collection(AppConstants.machinesCollection)
          .doc(reservation.machineId)
          .update({'status': MachineStatus.disponible.name});

      // Save to usage history
      await _firestore.collection(AppConstants.usageHistoryCollection).add({
        'machineId': reservation.machineId,
        'machineName': reservation.machineName,
        'reservationId': reservationId,
        'userId': reservation.userId,
        'userName': reservation.userName,
        'projectName': reservation.projectName,
        'hoursUsed': actualHours,
        'consumablesUsed': consumablesUsed.map((c) => c.toMap()).toList(),
        'totalCost': totalCost,
        'date': Timestamp.fromDate(now),
      });

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancelReservation(String reservationId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.reservationsCollection)
          .doc(reservationId)
          .get();

      if (!doc.exists) return false;

      final reservation = Reservation.fromFirestore(doc);

      await _firestore
          .collection(AppConstants.reservationsCollection)
          .doc(reservationId)
          .update({'status': ReservationStatus.cancelada.name});

      // Update machine status
      await _firestore
          .collection(AppConstants.machinesCollection)
          .doc(reservation.machineId)
          .update({'status': MachineStatus.disponible.name});

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void selectReservation(Reservation reservation) {
    _selectedReservation = reservation;
    notifyListeners();
  }

  void clearSelection() {
    _selectedReservation = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
