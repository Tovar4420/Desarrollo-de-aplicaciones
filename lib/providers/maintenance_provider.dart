import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:printloan/models/maintenance_model.dart';
import 'package:printloan/models/machine_model.dart';
import 'package:printloan/utils/constants.dart';

class MaintenanceProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Maintenance> _maintenanceList = [];
  bool _isLoading = false;
  String? _error;

  List<Maintenance> get maintenanceList => _maintenanceList;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Maintenance> get pendingMaintenance =>
      _maintenanceList.where((m) => m.isPending).toList();

  List<Maintenance> get inProgressMaintenance =>
      _maintenanceList.where((m) => m.isInProgress).toList();

  Future<void> loadAllMaintenance() async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection(AppConstants.maintenanceCollection)
          .orderBy('scheduledDate', descending: true)
          .get();

      _maintenanceList =
          snapshot.docs.map((doc) => Maintenance.fromFirestore(doc)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Stream<List<Maintenance>> streamMaintenance() {
    return _firestore
        .collection(AppConstants.maintenanceCollection)
        .orderBy('scheduledDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Maintenance.fromFirestore(doc))
            .toList());
  }

  Stream<List<Maintenance>> streamMachineMaintenance(String machineId) {
    return _firestore
        .collection(AppConstants.maintenanceCollection)
        .where('machineId', isEqualTo: machineId)
        .orderBy('scheduledDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Maintenance.fromFirestore(doc))
            .toList());
  }

  Future<bool> scheduleMaintenance({
    required String machineId,
    required String machineName,
    required MaintenanceType type,
    required String description,
    required DateTime scheduledDate,
    required double estimatedHours,
    required double hoursAtMaintenance,
    String? technicianId,
    String? technicianName,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final maintenance = Maintenance(
        id: '',
        machineId: machineId,
        machineName: machineName,
        type: type,
        status: MaintenanceStatus.programado,
        description: description,
        technicianId: technicianId,
        technicianName: technicianName,
        scheduledDate: scheduledDate,
        estimatedHours: estimatedHours,
        hoursAtMaintenance: hoursAtMaintenance,
        partsReplaced: [],
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection(AppConstants.maintenanceCollection)
          .add(maintenance.toFirestore());

      await loadAllMaintenance();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> startMaintenance(String maintenanceId, String machineId) async {
    try {
      final now = DateTime.now();

      await _firestore
          .collection(AppConstants.maintenanceCollection)
          .doc(maintenanceId)
          .update({
        'status': MaintenanceStatus.enProgreso.name,
        'startDate': Timestamp.fromDate(now),
      });

      // Update machine status
      await _firestore
          .collection(AppConstants.machinesCollection)
          .doc(machineId)
          .update({'status': MachineStatus.mantenimiento.name});

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> completeMaintenance({
    required String maintenanceId,
    required String machineId,
    required double actualHours,
    required List<String> partsReplaced,
    String? notes,
    double? cost,
  }) async {
    try {
      final now = DateTime.now();

      await _firestore
          .collection(AppConstants.maintenanceCollection)
          .doc(maintenanceId)
          .update({
        'status': MaintenanceStatus.completado.name,
        'completedDate': Timestamp.fromDate(now),
        'actualHours': actualHours,
        'partsReplaced': partsReplaced,
        'notes': notes,
        'cost': cost,
      });

      // Update machine status and reset maintenance hours
      final machineDoc = await _firestore
          .collection(AppConstants.machinesCollection)
          .doc(machineId)
          .get();

      if (machineDoc.exists) {
        final machine = Machine.fromFirestore(machineDoc);
        await _firestore
            .collection(AppConstants.machinesCollection)
            .doc(machineId)
            .update({
          'status': MachineStatus.disponible.name,
          'hoursUntilMaintenance': machine.maintenanceIntervalHours,
          'lastMaintenanceDate': Timestamp.fromDate(now),
        });
      }

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancelMaintenance(String maintenanceId) async {
    try {
      await _firestore
          .collection(AppConstants.maintenanceCollection)
          .doc(maintenanceId)
          .update({'status': MaintenanceStatus.cancelado.name});

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> assignTechnician(
      String maintenanceId, String technicianId, String technicianName) async {
    try {
      await _firestore
          .collection(AppConstants.maintenanceCollection)
          .doc(maintenanceId)
          .update({
        'technicianId': technicianId,
        'technicianName': technicianName,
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
