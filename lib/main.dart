import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'controllers/auth_controller.dart';
import 'firebase_options.dart';
import 'utils/env_loader.dart';
import 'views/home_mapa_view.dart';
import 'views/login_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EnvConfig.ensureLoaded();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const AdotaTeresinaApp());
}

class AdotaTeresinaApp extends StatelessWidget {
  const AdotaTeresinaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AdoTHE - Abrigos Teresina',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F5FC),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5B21B6),
          primary: const Color(0xFF5B21B6),
          surface: const Color(0xFFF7F5FC),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF5B21B6),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFEDE9FE),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: Color(0xFF5B21B6));
            }
            return IconThemeData(color: Colors.grey.shade700);
          }),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      initialRoute: '/login',
      onGenerateRoute: (settings) {
        if (settings.name == '/home' &&
            AuthController.instance.podeAcessarApp) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => const HomeMapaView(),
          );
        }
        return MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/login'),
          builder: (_) => const LoginView(),
        );
      },
    );
  }
}
