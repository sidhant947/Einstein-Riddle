import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'data/services/game_storage_service.dart';
import 'ui/features/game/view_models/game_provider.dart';
import 'ui/features/game/views/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  
  final storageService = GameStorageService();
  await storageService.init();

  runApp(
    ProviderScope(
      overrides: [
        gameStorageServiceProvider.overrideWithValue(storageService),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Einstein Riddle',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF1B2620),
        primaryColor: const Color(0xFFE4EBE7),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFE4EBE7),
          onPrimary: Color(0xFF1B2620),
          secondary: Color(0xFF3A4D43),
          onSecondary: Color(0xFFE4EBE7),
          surface: Color(0xFF1B2620),
          onSurface: Color(0xFFE4EBE7),
          error: Colors.redAccent,
          onError: Colors.white,
          outline: Color(0xFF3A4D43),
          outlineVariant: Color(0xFF3A4D43),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1B2620),
          foregroundColor: Color(0xFFE4EBE7),
          elevation: 0,
        ),
        listTileTheme: const ListTileThemeData(
          textColor: Color(0xFFE4EBE7),
          iconColor: Color(0xFFE4EBE7),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFE4EBE7),
            side: const BorderSide(color: Color(0xFF3A4D43)),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFDCA134),
            foregroundColor: const Color(0xFF1B2620),
          ),
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
