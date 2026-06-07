import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/service_locator.dart';
import 'core/database/database_helper.dart';
import 'viewmodels/index.dart';
import 'views/index.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Do not reset the local database on startup so current data is preserved.
  const bool resetDatabaseOnStartup = false;
  if (resetDatabaseOnStartup) {
    await DatabaseHelper.instance.resetDatabase();
  }

  // Initialize database
  await DatabaseHelper.instance.database;

  setupServiceLocator();
  runApp(const PerpusDigitalApp());
}

class PerpusDigitalApp extends StatelessWidget {
  const PerpusDigitalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthViewModel>(
          create: (_) => getIt<AuthViewModel>(),
        ),
        ChangeNotifierProvider<HomeViewModel>(
          create: (_) => getIt<HomeViewModel>()..initialize(),
        ),
        ChangeNotifierProvider<PeminjamanViewModel>(
          create: (_) => getIt<PeminjamanViewModel>()..initialize(),
        ),
        ChangeNotifierProvider<ProfileViewModel>(
          create: (_) => getIt<ProfileViewModel>(),
        ),
      ],
      child: MaterialApp(
        title: 'PerpusDigital',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: const Color(0xFF2196F3),
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2196F3)),
          useMaterial3: true,
          fontFamily: 'Sans-serif',
        ),
        home: Consumer<AuthViewModel>(
          builder: (context, authViewModel, _) {
            return authViewModel.isLoggedIn ? const MainNav() : const SplashScreen();
          },
        ),
      ),
    );
  }
}