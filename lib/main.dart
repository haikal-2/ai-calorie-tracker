import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/core/app_theme.dart';
import 'package:ai_calorie_tracker/screens/auth/splash_screen.dart';
import 'package:ai_calorie_tracker/services/auth_service.dart';
import 'package:ai_calorie_tracker/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService.instance.tryInitialize();
  await NotificationService.instance.initialize();
  runApp(AICalorieTrackerApp());
}

class AICalorieTrackerApp extends StatelessWidget {
  AICalorieTrackerApp({super.key});

  final AppState _appState = AppState();

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      appState: _appState,
      child: MaterialApp(
        title: 'AI Calorie Tracker',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
