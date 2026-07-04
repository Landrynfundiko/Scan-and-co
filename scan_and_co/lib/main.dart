import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/history_service.dart';
import 'screens/home_screen.dart';
import 'screens/generator_screen.dart';
import 'screens/scanner_screen.dart';
import 'screens/history_screen.dart';
import 'utils/theme.dart';

/// Point d'entrée de l'application Scan & Co.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final historyService = HistoryService(prefs);

  runApp(ScanAndCoApp(historyService: historyService));
}

class ScanAndCoApp extends StatelessWidget {
  const ScanAndCoApp({super.key, required this.historyService});

  final HistoryService historyService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Scan & Co',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: MainShell(historyService: historyService),
    );
  }
}

/// Shell principal avec bottom navigation bar.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.historyService});

  final HistoryService historyService;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(historyService: widget.historyService),
      ScannerScreen(historyService: widget.historyService),
      const GeneratorScreen(),
      HistoryScreen(historyService: widget.historyService),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_scanner),
            label: 'Scanner',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_2_outlined),
            activeIcon: Icon(Icons.qr_code_2),
            label: 'Générer',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'Historique',
          ),
        ],
      ),
    );
  }
}
