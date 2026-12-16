import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'catalog_screen.dart';
import 'auth_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = true;
  try {
    await Firebase.initializeApp();
  } catch (_) {
    firebaseReady = false;
  }
  runApp(FoxplayApp(firebaseReady: firebaseReady));
}

class FoxplayApp extends StatelessWidget {
  const FoxplayApp({required this.firebaseReady, super.key});

  final bool firebaseReady;

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFFF7626);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: Brightness.dark,
      surface: const Color(0xFF171719),
    );

    return MaterialApp(
      title: 'FOXPLAY',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme.copyWith(
          primary: accent,
          secondary: const Color(0xFFFF9A56),
          surface: const Color(0xFF171719),
        ),
        scaffoldBackgroundColor: const Color(0xFF0D0D0F),
        cardColor: const Color(0xFF171719),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0D0D0F),
          surfaceTintColor: Colors.transparent,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF151517),
          indicatorColor: accent.withValues(alpha: 0.18),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF19191C),
          hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.48)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: accent),
          ),
        ),
      ),
      home: CatalogScreen(
        authRepository: FirebaseAuthRepository(
          isConfigured: firebaseReady,
        ),
      ),
    );
  }
}
