import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';
import '../models/model_transaction.dart';

class AppSessionState {
  final bool isFirstRun;
  final bool isUnlocked;

  AppSessionState({
    required this.isFirstRun,
    required this.isUnlocked,
  });

  AppSessionState copyWith({
    bool? isFirstRun,
    bool? isUnlocked,
  }) {
    return AppSessionState(
      isFirstRun: isFirstRun ?? this.isFirstRun,
      isUnlocked: isUnlocked ?? this.isUnlocked,
    );
  }
}

class AppSessionCubit extends Cubit<AppSessionState> {
  final _storage = const FlutterSecureStorage();
  DateTime? _backgroundTimestamp;

  AppSessionCubit()
    : super(AppSessionState(isUnlocked: false, isFirstRun: true)) {
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    final pin = await _storage.read(key: 'user_pin');
    // Если PIN найден в памяти телефона, значит это НЕ первый запуск
    if (pin != null) {
      emit(state.copyWith(isFirstRun: false, isUnlocked: false));
    } else {
      emit(state.copyWith(isFirstRun: true, isUnlocked: false));
    }
  }

  void unlock() {
    emit(state.copyWith(isUnlocked: true));
  }

  void lock() {
    emit(state.copyWith(isUnlocked: false));
  }

  void setFirstRun(bool value) {
    emit(state.copyWith(isFirstRun: value));
  }

  void markRegistrationComplete() {
    emit(state.copyWith(isFirstRun: false, isUnlocked: true));
  }

  void recordBackgroundTime() {
    _backgroundTimestamp = DateTime.now();
  }

  void checkLockTimeout() {
    if (_backgroundTimestamp == null) return;

    final now = DateTime.now();
    final difference = now.difference(_backgroundTimestamp!);

    // Если прошло больше минуты, блокируем приложение
    if (difference.inSeconds > 60) {
      lock();
    }
    _backgroundTimestamp = null; // Сбрасываем метку
  }

  Future<void> setPin(String pin) async {
    await _storage.write(key: 'user_pin', value: pin);
    emit(state.copyWith(isFirstRun: false, isUnlocked: true));
  }

  Future<void> logout() async {
    // Полностью очищаем защищенное хранилище
    await _storage.delete(key: 'user_pin');
    
    // Очищаем локальные коробки Hive для безопасности
    final settingsBox = Hive.box('settings');
    await settingsBox.clear();
    
    final historyBox = Hive.box<ModelTransaction>('history');
    await historyBox.clear();

    emit(AppSessionState(isFirstRun: true, isUnlocked: false));
  }
}
