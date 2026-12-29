import 'package:material_ui/material_ui.dart';
import 'screens/exp5_multithreading_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Exp5App());
}

class Exp5App extends StatelessWidget {
  const Exp5App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'IdeaSphere - Background Processing',
      theme: AppTheme.lightTheme,
      home: const Exp5MultithreadingScreen(),
    );
  }
}
