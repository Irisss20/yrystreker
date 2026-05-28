import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/enter_auth_cubit.dart';
import '../cubits/app_session_cubit.dart';
import '../components/my_gradient.dart';

class CodEnterPage extends StatelessWidget {
  const CodEnterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EnterAuthCubit(),
      child: PopScope(
        canPop: false,
        child: Scaffold(
          body: BlocConsumer<EnterAuthCubit, EnterAuthState>(
            listener: (context, state) {
              if (state.isSuccess) {
                context.read<AppSessionCubit>().unlock();
              }
              if (state.isError) {
                ScaffoldMessenger.of(context).clearSnackBars();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message.isNotEmpty ? state.message : 'Неверный код!'),
                    backgroundColor: const Color(0xFFE11D48),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                );
              }
            },
            builder: (context, state) {
              return Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: darkSurfaceGradient,
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      const Spacer(flex: 2),
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE11D48).withOpacity(0.1),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFE11D48).withOpacity(0.2),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.fingerprint_rounded,
                          size: 60,
                          color: Color(0xFFE11D48),
                        ),
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        'Вход в кабинет',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Введите PIN-код авторизации',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 48),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          4,
                          (index) => _buildDot(index < state.code.length),
                        ),
                      ),
                      const Spacer(flex: 2),
                      _buildKeypad(context),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDot(bool filled) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(horizontal: 12),
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? const Color(0xFFE11D48) : Colors.transparent,
        border: Border.all(
          color: filled ? const Color(0xFFE11D48) : Colors.white24,
          width: 2.5,
        ),
        boxShadow: filled
            ? [
                BoxShadow(
                  color: const Color(0xFFE11D48).withOpacity(0.6),
                  blurRadius: 12,
                  spreadRadius: 2,
                )
              ]
            : [],
      ),
    );
  }

  Widget _buildKeypad(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 44),
      child: Column(
        children: [
          for (var row in [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9']
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: row.map((d) => _keyButton(context, d)).toList(),
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _iconButton(
                context,
                Icons.fingerprint,
                () => context.read<EnterAuthCubit>().authenticateBiometrically(),
              ),
              _keyButton(context, '0'),
              _iconButton(
                context,
                Icons.backspace_outlined,
                () => context.read<EnterAuthCubit>().deleteDigit(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _keyButton(BuildContext context, String digit) {
    return InkWell(
      onTap: () => context.read<EnterAuthCubit>().addDigit(digit),
      borderRadius: BorderRadius.circular(40),
      child: Container(
        width: 76,
        height: 76,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.04),
          border: Border.all(color: Colors.white.withOpacity(0.02), width: 1),
        ),
        child: Center(
          child: Text(
            digit,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _iconButton(BuildContext context, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(40),
      child: Container(
        width: 76,
        height: 76,
        child: Icon(
          icon,
          color: Colors.white60,
          size: 28,
        ),
      ),
    );
  }
}
