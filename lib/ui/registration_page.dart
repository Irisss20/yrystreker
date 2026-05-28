import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../components/my_gradient.dart';
import '../cubits/registration_cubit.dart';
import '../cubits/app_session_cubit.dart';

class RegistrationPage extends StatelessWidget {
  const RegistrationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RegistrationCubit(),
      child: Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(gradient: darkSurfaceGradient),
          child: SafeArea(
            child: BlocConsumer<RegistrationCubit, RegistrState>(
              listener: (context, state) {},
              builder: (context, state) {
                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Column(
                          children: [
                            const SizedBox(height: 60),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE11D48).withOpacity(0.1),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFFE11D48).withOpacity(0.2), width: 1.5),
                              ),
                              child: const Icon(Icons.auto_awesome_rounded, size: 48, color: Color(0xFFE11D48)),
                            ),
                            const SizedBox(height: 32),
                            const Text(
                              "Создание аккаунта",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -1,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "Настройте ваш защищенный PIN-код",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 15, fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 48),
                            _buildEmailField(context),
                            const SizedBox(height: 40),
                            _buildPinStatus(state.pin.length),
                          ],
                        ),
                      ),
                    ),
                    _buildBottomSection(context, state),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailField(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: TextField(
        onChanged: (val) => context.read<RegistrationCubit>().updateEmail(val),
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        keyboardType: TextInputType.emailAddress,
        decoration: InputDecoration(
          hintText: "Электронная почта",
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.25)),
          prefixIcon: const Icon(Icons.alternate_email_rounded, color: Color(0xFFE11D48)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 20),
        ),
      ),
    );
  }

  Widget _buildPinStatus(int length) {
    return Column(
      children: [
        Text(
          "ПРИДУМАЙТЕ ПИН-КОД",
          style: TextStyle(
            color: Colors.white.withOpacity(0.3),
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (index) {
            bool filled = index < length;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 10),
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled ? const Color(0xFFE11D48) : Colors.white12,
                boxShadow: filled ? [BoxShadow(color: const Color(0xFFE11D48).withOpacity(0.5), blurRadius: 10)] : [],
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildBottomSection(BuildContext context, RegistrState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
      decoration: BoxDecoration(
        color: const Color(0xFF140709).withOpacity(0.6),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: Colors.white.withOpacity(0.01), width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildKeyboard(context),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              onPressed: state.isValid && !state.isSubmitting
                  ? () async {
                      bool ok = await context.read<RegistrationCubit>().saveRegistration();
                      if (ok && context.mounted) {
                        context.read<AppSessionCubit>().markRegistrationComplete();
                        context.go('/');
                      }
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE11D48),
                disabledBackgroundColor: Colors.white.withOpacity(0.05),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: state.isSubmitting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("СОХРАНИТЬ И ВОЙТИ", style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeyboard(BuildContext context) {
    final cubit = context.read<RegistrationCubit>();
    return Column(
      children: [
        for (var row in [['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9']])
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: row.map((d) => _keyButton(d, cubit)).toList(),
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const SizedBox(width: 60),
            _keyButton("0", cubit),
            SizedBox(
              width: 60,
              child: IconButton(
                icon: const Icon(Icons.backspace_rounded, color: Colors.white54),
                onPressed: () => cubit.deleteDigit(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _keyButton(String digit, RegistrationCubit cubit) {
    return InkWell(
      onTap: () => cubit.addDigit(digit),
      borderRadius: BorderRadius.circular(30),
      child: Container(
        width: 60,
        height: 60,
        alignment: Alignment.center,
        child: Text(
          digit,
          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
