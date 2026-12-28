import 'package:material_ui/material_ui.dart';
import 'screens/exp4_notifications_screen.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  NotificationService.instance.initialize();
  runApp(const Exp4App());
}

class Exp4App extends StatelessWidget {
  const Exp4App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'IdeaSphere - Exp 4 Notification Manager',
      theme: AppTheme.lightTheme,
      home: const Exp4NotificationsScreen(),
    );
  }
}
