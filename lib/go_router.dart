import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'ui/splash_sceen.dart';
import 'ui/registration_page.dart';
import 'ui/cod_enter_page.dart';
import 'ui/add_operation.dart';
import 'ui/history_page.dart';
import 'ui/statistic_page.dart';
import 'ui/settings_page.dart';
import 'ui/filters_page.dart';
import 'components/main_navigation_container.dart';
import 'cubits/app_session_cubit.dart';

class AppRouter {
  final AppSessionCubit appSessionCubit;
  AppRouter(this.appSessionCubit);

  late final GoRouter router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(appSessionCubit.stream),
    redirect: (context, state) {
      final session = appSessionCubit.state;
      
      final isSplash = state.matchedLocation == '/splash';
      final isRegister = state.matchedLocation == '/register';
      final isAuth = state.matchedLocation == '/code_enter_page';
      
      // Загрузка SplashPage
      if (isSplash) return null;

      // ЛОГИКА ПЕРВОГО ЗАПУСКА: разрешаем ТОЛЬКО страницу регистрации
      if (session.isFirstRun) {
        return isRegister ? null : '/register';
      }
      
      // Если не разблокировано — только ввод пин-кода:
      if (!session.isUnlocked) {
        return isAuth ? null : '/code_enter_page';
      }
      
      // ЕСЛИ РАЗБЛОКИРОВАНО
      if (session.isUnlocked && (isRegister || isAuth)) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash', 
        builder: (context, state) => const SplashSceen(),
      ),
      GoRoute(
        path: '/register', 
        builder: (context, state) => const RegistrationPage(),
      ),
      GoRoute(
        path: '/code_enter_page',
        builder: (context, state) => const CodEnterPage(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const MainNavigationContainer(),
      ),
      GoRoute(
        path: '/add_operation', 
        builder: (context, state) => const AddOperationPage(),
      ),
      GoRoute(
        path: '/filters_page', 
        builder: (context, state) => const FiltersPage(),
      ),
      GoRoute(
        path: '/history_page', 
        builder: (context, state) => const HistoryPage(),
      ),
      GoRoute(
        path: '/statistic_page',
        builder: (context, state) => const StatisticPage(),
      ),
      GoRoute(
        path: '/settings', 
        builder: (context, state) => const SettingsPage(),
      ),
    ],
  );
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
