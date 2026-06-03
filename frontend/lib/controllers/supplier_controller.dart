import 'package:flutter/foundation.dart';
import '../models/supplier.dart';
import '../services/api_service.dart';

class SupplierController extends ChangeNotifier {
  List<Supplier> _suppliers = [];
  bool _isLoading = false;
  String? _error;

  List<Supplier> get suppliers => _suppliers;
  bool get isLoading => _isLoading;
  String? get error => _error;
  double get totalMonthly => _suppliers.where((s) => s.active).fold(0.0, (sum, s) => sum + s.monthlyAmount);

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _suppliers = await ApiService.getSuppliers();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> create(Map<String, dynamic> body) async {
    try {
      final s = await ApiService.createSupplier(body);
      _suppliers.add(s);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> update(int id, Map<String, dynamic> body) async {
    try {
      final updated = await ApiService.updateSupplier(id, body);
      final idx = _suppliers.indexWhere((s) => s.id == id);
      if (idx != -1) _suppliers[idx] = updated;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> delete(int id) async {
    try {
      await ApiService.deleteSupplier(id);
      _suppliers.removeWhere((s) => s.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
