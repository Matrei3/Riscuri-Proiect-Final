import 'package:flutter/foundation.dart';
import '../models/monthly_bill.dart';
import '../models/apartment.dart';
import '../services/api_service.dart';

class BillingController extends ChangeNotifier {
  List<MonthlyBill> _bills = [];
  List<Map<String, dynamic>> _waterIndexes = [];
  Map<String, dynamic>? _gasInvoice;
  bool _isLoading = false;
  String? _error;
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  List<MonthlyBill> get bills => _bills;
  List<Map<String, dynamic>> get waterIndexes => _waterIndexes;
  Map<String, dynamic>? get gasInvoice => _gasInvoice;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get selectedMonth => _selectedMonth;
  int get selectedYear => _selectedYear;

  int get paidCount => _bills.where((b) => b.paid).length;
  int get unpaidCount => _bills.where((b) => !b.paid).length;
  double get totalAmount => _bills.fold(0.0, (s, b) => s + b.totalAmount);
  double get collectedAmount => _bills.where((b) => b.paid).fold(0.0, (s, b) => s + b.totalAmount);

  void setMonth(int month, int year) {
    _selectedMonth = month;
    _selectedYear = year;
    notifyListeners();
  }

  Future<void> loadBills() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _bills = await ApiService.getBills(_selectedMonth, _selectedYear);
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadWaterIndexes(List<Apartment> apartments) async {
    try {
      _waterIndexes = await ApiService.getWaterIndexes(_selectedMonth, _selectedYear);
    } catch (e) {
      _waterIndexes = [];
    }
    notifyListeners();
  }

  Future<void> loadGasInvoice() async {
    try {
      _gasInvoice = await ApiService.getGasInvoice(_selectedMonth, _selectedYear);
    } catch (e) {
      _gasInvoice = null;
    }
    notifyListeners();
  }

  Future<bool> saveWaterIndex(int apartmentId, double previousIndex, double currentIndex) async {
    try {
      await ApiService.upsertWaterIndex({
        'apartment_id': apartmentId,
        'month': _selectedMonth,
        'year': _selectedYear,
        'previous_index': previousIndex,
        'current_index': currentIndex,
      });
      await loadWaterIndexes([]);
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> saveGasInvoice(double totalAmount) async {
    try {
      await ApiService.upsertGasInvoice({
        'month': _selectedMonth,
        'year': _selectedYear,
        'total_amount': totalAmount,
      });
      await loadGasInvoice();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> generateBills() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _bills = await ApiService.generateBills(_selectedMonth, _selectedYear);
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> markPaid(int billId, bool paid) async {
    try {
      final today = DateTime.now();
      final body = paid
          ? {'paid': true, 'paid_date': '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}'}
          : {'paid': false, 'paid_date': null};
      final updated = await ApiService.updateBill(billId, body);
      final idx = _bills.indexWhere((b) => b.id == billId);
      if (idx != -1) _bills[idx] = updated;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<void> exportExcel() async {
    try {
      final bytes = await ApiService.exportExcel(_selectedMonth, _selectedYear);
      // Web download via dart:html
      // ignore: avoid_web_libraries_in_flutter
      final blob = _createBlob(bytes);
      _downloadBlob(blob, 'intretinere_${_selectedYear}_${_selectedMonth.toString().padLeft(2, '0')}.xlsx');
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  dynamic _createBlob(List<int> bytes) {
    // ignore: undefined_prefixed_name
    return null; // replaced by platform-specific code in view
  }

  void _downloadBlob(dynamic blob, String filename) {}

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
