import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'models/model_transaction.dart';
import 'river_states/local_sum_provider.dart';
import 'river_states/currencyProvider.dart';
import 'cubits/app_session_cubit.dart';
import 'go_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(ModelTransactionAdapter());
  }

  await Hive.openBox<ModelTransaction>('history');
  await Hive.openBox('settings');

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocalSumProvider()),
        ChangeNotifierProvider(create: (_) => CurrencyProvider()),
        BlocProvider(create: (_) => AppSessionCubit()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appSessionCubit = context.read<AppSessionCubit>();
    final appRouter = AppRouter(appSessionCubit);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'yBank',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE11D48),
          primary: const Color(0xFFE11D48),
          secondary: const Color(0xFF9F1239),
          surface: Colors.white,
          background: const Color(0xFFFCF9F9),
        ),
        scaffoldBackgroundColor: const Color(0xFFFCF9F9),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Color(0xFF2E1A1C),
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
          iconTheme: IconThemeData(color: Color(0xFF2E1A1C)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        cardTheme: const CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
          color: Colors.white,
        ),
      ),
      routerConfig: appRouter.router,
    );
  }
}
