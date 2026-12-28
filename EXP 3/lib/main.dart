import 'package:material_ui/material_ui.dart';
import 'screens/experiments/exp3_sqlite_ideas_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Exp3App());
}

class Exp3App extends StatelessWidget {
  const Exp3App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'IdeaSphere - Exp 3 SQLite Ideas',
      theme: AppTheme.lightTheme,
      home: const Exp3SqliteIdeasScreen(),
    );
  }
}
