import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class AppSessionProvider extends ChangeNotifier {
  bool _isFirstRun = true;
  bool _isUnlocked = false;

  bool get isFirstRun => _isFirstRun;
  bool get isUnlocked => _isUnlocked;

  AppSessionProvider() {
    _loadSession();
  }

  void _loadSession() {
    final box = Hive.box('settings');
    _isFirstRun = box.get('isFirstRun', defaultValue: true);
    // If it's not the first run, it starts locked
    _isUnlocked = _isFirstRun; 
    notifyListeners();
  }

  void setPin(String pin) {
    final box = Hive.box('settings');
    box.put('pin', pin);
    box.put('isFirstRun', false);
    _isFirstRun = false;
    _isUnlocked = true;
    notifyListeners();
  }

  bool unlock(String pin) {
    final box = Hive.box('settings');
    if (box.get('pin') == pin) {
      _isUnlocked = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  void lock() {
    _isUnlocked = false;
    notifyListeners();
  }
  
  // Proxy for the router to listen to
  Stream<AppSessionProvider> get stream async* {
    yield this;
  }
}
