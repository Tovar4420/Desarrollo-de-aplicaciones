import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:printloan/models/machine_model.dart';
import 'package:printloan/utils/constants.dart';

class MachinesProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Machine> _machines = [];
  Machine? _selectedMachine;
  bool _isLoading = false;
  String? _error;

  List<Machine> get machines => _machines;
  Machine? get selectedMachine => _selectedMachine;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Machine> get availableMachines =>
      _machines.where((m) => m.isAvailable).toList();

  List<Machine> get machinesNeedingMaintenance =>
      _machines.where((m) => m.needsMaintenance).toList();

  Future<void> loadMachines() async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection(AppConstants.machinesCollection)
          .orderBy('name')
          .get();

      _machines = snapshot.docs.map((doc) => Machine.fromFirestore(doc)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Stream<List<Machine>> streamMachines() {
    return _firestore
        .collection(AppConstants.machinesCollection)
        .orderBy('name')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Machine.fromFirestore(doc)).toList());
  }

  Future<Machine?> getMachine(String id) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.machinesCollection)
          .doc(id)
          .get();

      if (doc.exists) {
        _selectedMachine = Machine.fromFirestore(doc);
        notifyListeners();
        return _selectedMachine;
      }
      return null;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> addMachine(Machine machine) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore
          .collection(AppConstants.machinesCollection)
          .add(machine.toFirestore());

      await loadMachines();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateMachine(Machine machine) async {
    try {
      await _firestore
          .collection(AppConstants.machinesCollection)
          .doc(machine.id)
          .update(machine.toFirestore());

      final index = _machines.indexWhere((m) => m.id == machine.id);
      if (index != -1) {
        _machines[index] = machine;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateMachineStatus(String machineId, MachineStatus status) async {
    try {
      await _firestore
          .collection(AppConstants.machinesCollection)
          .doc(machineId)
          .update({'status': status.name});

      final index = _machines.indexWhere((m) => m.id == machineId);
      if (index != -1) {
        _machines[index] = _machines[index].copyWith(status: status);
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> blockMachine(String machineId, String reason) async {
    try {
      await _firestore
          .collection(AppConstants.machinesCollection)
          .doc(machineId)
          .update({
        'isBlocked': true,
        'blockReason': reason,
        'status': MachineStatus.bloqueada.name,
      });

      final index = _machines.indexWhere((m) => m.id == machineId);
      if (index != -1) {
        _machines[index] = _machines[index].copyWith(
          isBlocked: true,
          blockReason: reason,
          status: MachineStatus.bloqueada,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> unblockMachine(String machineId) async {
    try {
      await _firestore
          .collection(AppConstants.machinesCollection)
          .doc(machineId)
          .update({
        'isBlocked': false,
        'blockReason': null,
        'status': MachineStatus.disponible.name,
      });

      final index = _machines.indexWhere((m) => m.id == machineId);
      if (index != -1) {
        _machines[index] = _machines[index].copyWith(
          isBlocked: false,
          blockReason: null,
          status: MachineStatus.disponible,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateMachineHours(String machineId, double hoursUsed) async {
    try {
      final machine = _machines.firstWhere((m) => m.id == machineId);
      final newTotalHours = machine.totalHoursUsed + hoursUsed;
      final newHoursUntilMaintenance = machine.hoursUntilMaintenance - hoursUsed;

      await _firestore
          .collection(AppConstants.machinesCollection)
          .doc(machineId)
          .update({
        'totalHoursUsed': newTotalHours,
        'hoursUntilMaintenance': newHoursUntilMaintenance,
      });

      final index = _machines.indexWhere((m) => m.id == machineId);
      if (index != -1) {
        _machines[index] = _machines[index].copyWith(
          totalHoursUsed: newTotalHours,
          hoursUntilMaintenance: newHoursUntilMaintenance,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetMaintenanceHours(String machineId) async {
    try {
      final machine = _machines.firstWhere((m) => m.id == machineId);

      await _firestore
          .collection(AppConstants.machinesCollection)
          .doc(machineId)
          .update({
        'hoursUntilMaintenance': machine.maintenanceIntervalHours,
        'lastMaintenanceDate': Timestamp.fromDate(DateTime.now()),
      });

      final index = _machines.indexWhere((m) => m.id == machineId);
      if (index != -1) {
        _machines[index] = _machines[index].copyWith(
          hoursUntilMaintenance: machine.maintenanceIntervalHours,
          lastMaintenanceDate: DateTime.now(),
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void selectMachine(Machine machine) {
    _selectedMachine = machine;
    notifyListeners();
  }

  void clearSelection() {
    _selectedMachine = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
