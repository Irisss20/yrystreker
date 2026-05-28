import 'package:flutter/material.dart';
import '../services/dollarApiService.dart';

class CurrencyProvider extends ChangeNotifier {
  final DollarApiService _apiService = DollarApiService();
  double _usdCourse = 0.0;
  bool _isLoading = false;

  double get usdCourse => _usdCourse;
  bool get isLoading => _isLoading;

  Future<void> fetchCurrency() async {
    _isLoading = true;
    notifyListeners();

    try {
      _usdCourse = await _apiService.getDollarCourse();
    } catch (e) {
      debugPrint("Error fetching currency: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
