import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/model_transaction.dart';

class LocalSumProvider extends ChangeNotifier {
  double _totalBalance = 0;
  double get real_totalBalance => _totalBalance;

  LocalSumProvider() {
    calculateTotalBalance();
  }

  void calculateTotalBalance() {
    final box = Hive.box<ModelTransaction>('history');
    double total = 0;
    for (var tx in box.values) {
      if (tx.type == 'income') {
        total += tx.amount;
      } else {
        total -= tx.amount;
      }
    }
    _totalBalance = total;
    notifyListeners();
  }

  // Метод для обновления
  void refresh() {
    calculateTotalBalance();
  }
}
