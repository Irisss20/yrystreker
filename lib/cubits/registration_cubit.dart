import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';

class RegistrState {
  final String email;
  final String pin;
  final bool isSubmitting;

  const RegistrState({
    this.email = '',
    this.pin = '',
    this.isSubmitting = false,
  });

  bool get isValid {
    final emailValid = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
    final pinValid = pin.length == 4;
    return emailValid && pinValid;
  }

  RegistrState copyWith({
    String? email,
    String? pin,
    bool? isSubmitting,
  }) {
    return RegistrState(
      email: email ?? this.email,
      pin: pin ?? this.pin,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

class RegistrationCubit extends Cubit<RegistrState> {
  RegistrationCubit() : super(const RegistrState());

  void updateEmail(String val) {
    emit(state.copyWith(email: val));
  }

  void addDigit(String digit) {
    if (state.pin.length < 4) {
      emit(state.copyWith(pin: state.pin + digit));
    }
  }

  void deleteDigit() {
    if (state.pin.isNotEmpty) {
      emit(state.copyWith(pin: state.pin.substring(0, state.pin.length - 1)));
    }
  }

  Future<bool> saveRegistration() async {
    emit(state.copyWith(isSubmitting: true));
    try {
      // Сохраняем PIN в Secure Storage
      const storage = FlutterSecureStorage();
      await storage.write(key: 'user_pin', value: state.pin);

      // Сохраняем остальные настройки в Hive
      final box = Hive.box('settings');
      await box.put('email', state.email);
      await box.put('isFirstRun', false);
      
      // Автоматически сохраняем имя пользователя как часть email до знака собачки
      final parts = state.email.split('@');
      if (parts.isNotEmpty) {
        await box.put('username', parts[0]);
      }
      
      emit(state.copyWith(isSubmitting: false));
      return true;
    } catch (e) {
      emit(state.copyWith(isSubmitting: false));
      return false;
    }
  }
}
