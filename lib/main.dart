import 'package:material_ui/material_ui.dart';
import 'presentation/screens/trip_planner_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TuiMobilityApp());
}

class TuiMobilityApp extends StatelessWidget {
  const TuiMobilityApp({super.key});

  @override
  Widget build(BuildContext context) {
    const brand = Color(0xFF087F68);
    return MaterialApp(
      title: 'TUI Mobility Hub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: brand, primary: brand),
        scaffoldBackgroundColor: const Color(0xFFF5F7F6),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF5F7F6),
          surfaceTintColor: Colors.transparent,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: brand,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ),
      home: const TripPlannerScreen(),
    );
  }
}
