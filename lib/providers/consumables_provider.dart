import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:printloan/models/consumable_model.dart';
import 'package:printloan/utils/constants.dart';

class ConsumablesProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Consumable> _consumables = [];
  bool _isLoading = false;
  String? _error;

  List<Consumable> get consumables => _consumables;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Consumable> get lowStockConsumables =>
      _consumables.where((c) => c.isLowStock).toList();

  List<Consumable> get outOfStockConsumables =>
      _consumables.where((c) => c.isOutOfStock).toList();

  List<Consumable> getConsumablesForMachine(String machineId) {
    return _consumables
        .where((c) => c.compatibleMachines.contains(machineId))
        .toList();
  }

  Future<void> loadConsumables() async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection(AppConstants.consumablesCollection)
          .orderBy('name')
          .get();

      _consumables =
          snapshot.docs.map((doc) => Consumable.fromFirestore(doc)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Stream<List<Consumable>> streamConsumables() {
    return _firestore
        .collection(AppConstants.consumablesCollection)
        .orderBy('name')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Consumable.fromFirestore(doc)).toList());
  }

  Future<bool> addConsumable(Consumable consumable) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore
          .collection(AppConstants.consumablesCollection)
          .add(consumable.toFirestore());

      await loadConsumables();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateConsumable(Consumable consumable) async {
    try {
      await _firestore
          .collection(AppConstants.consumablesCollection)
          .doc(consumable.id)
          .update(consumable.toFirestore());

      final index = _consumables.indexWhere((c) => c.id == consumable.id);
      if (index != -1) {
        _consumables[index] = consumable;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateStock(String consumableId, double newStock) async {
    try {
      await _firestore
          .collection(AppConstants.consumablesCollection)
          .doc(consumableId)
          .update({
        'currentStock': newStock,
        'lastRestockDate': Timestamp.fromDate(DateTime.now()),
      });

      final index = _consumables.indexWhere((c) => c.id == consumableId);
      if (index != -1) {
        _consumables[index] = _consumables[index].copyWith(
          currentStock: newStock,
          lastRestockDate: DateTime.now(),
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

  Future<bool> addStock(String consumableId, double quantity) async {
    try {
      final consumable = _consumables.firstWhere((c) => c.id == consumableId);
      final newStock = consumable.currentStock + quantity;

      return await updateStock(consumableId, newStock);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> reduceStock(String consumableId, double quantity) async {
    try {
      final consumable = _consumables.firstWhere((c) => c.id == consumableId);
      final newStock = (consumable.currentStock - quantity).clamp(0.0, double.infinity);

      await _firestore
          .collection(AppConstants.consumablesCollection)
          .doc(consumableId)
          .update({'currentStock': newStock});

      final index = _consumables.indexWhere((c) => c.id == consumableId);
      if (index != -1) {
        _consumables[index] = _consumables[index].copyWith(currentStock: newStock);
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteConsumable(String consumableId) async {
    try {
      await _firestore
          .collection(AppConstants.consumablesCollection)
          .doc(consumableId)
          .delete();

      _consumables.removeWhere((c) => c.id == consumableId);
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
