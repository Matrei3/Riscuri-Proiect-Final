import 'package:flutter/foundation.dart';
import '../models/apartment.dart';
import '../services/api_service.dart';

class ApartmentController extends ChangeNotifier {
  List<Apartment> _apartments = [];
  bool _isLoading = false;
  String? _error;

  List<Apartment> get apartments => _apartments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _apartments = await ApiService.getApartments();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> create(Map<String, dynamic> body) async {
    try {
      final apt = await ApiService.createApartment(body);
      _apartments.add(apt);
      _apartments.sort((a, b) => a.number.compareTo(b.number));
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
      final updated = await ApiService.updateApartment(id, body);
      final idx = _apartments.indexWhere((a) => a.id == id);
      if (idx != -1) _apartments[idx] = updated;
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
      await ApiService.deleteApartment(id);
      _apartments.removeWhere((a) => a.id == id);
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
