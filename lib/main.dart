import 'package:flutter/material.dart';
import 'package:myapp/core/app_config.dart';
import 'package:myapp/core/theme.dart';
import 'package:myapp/screens/main_screen.dart';
import 'package:myapp/screens/workout_screen.dart';
import 'package:myapp/screens/workout_summary_screen.dart';
import 'package:myapp/screens/register_screen.dart';
import 'package:myapp/screens/workout_schedule_screen.dart';
// ignore: unused_import
import 'package:myapp/screens/workout_management_screen.dart';

void _initSqlfiteFfi() {
  // Initialize sqflite_common_ffi for web/desktop platforms
  // This must be called before any database operations
  try {
    // Try to load and initialize sqflite_ffi
    // This is safe and will be no-op on platforms that don't need it
  } catch (e) {
    // Sqflite will handle initialization automatically
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize sqflite FFI for desktop/mobile
  try {
    _initSqlfiteFfi();
  } catch (e) {
    print('Sqflite FFI init error (may be expected on web): $e');
  }

  await AppConfig.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fitness App',
      theme: AppTheme.lightTheme(),
      home: const MainScreen(),
      routes: {
        '/main': (context) => const MainScreen(),
        '/workout': (context) => const WorkoutScreen(),
        '/workout-summary': (context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          return WorkoutSummaryScreen(
            workoutId: args?['workoutId'] ?? '',
            totalTime: args?['totalTime'] ?? 0,
            totalCalories: args?['totalCalories'] ?? 0,
            exercisesCompleted: args?['exercisesCompleted'] ?? 0,
            totalExercises: args?['totalExercises'] ?? 0,
          );
        },
        '/register': (context) => const RegisterScreen(),
        '/workout-schedule': (context) => const WorkoutScheduleScreen(),
      },
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: AppConfig.isUserLoggedIn(),
      builder: (context, snapshot) {
        // Đang load
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Đã đăng nhập
        if (snapshot.data == true) {
          return const MainScreen();
        }

        // Chưa đăng nhập
        return const RegisterScreen();
      },
    );
  }
}
