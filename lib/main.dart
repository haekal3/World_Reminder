import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/app_provider.dart';

// (Import views tetap sama)
import 'views/home_screen.dart';
import 'views/library_screen.dart';
import 'views/add_word_screen.dart';
import 'views/quiz_screen.dart';
import 'views/settings_screen.dart';

void main() async {
  // Baris ini wajib ada jika kita butuh persiapan data sebelum aplikasi menggambar layar
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    ChangeNotifierProvider(
      // Memanggil initApp() untuk menarik data dari SQLite dan SharedPreferences
      create: (context) => AppProvider()..initApp(),
      child: const WordReminderApp(),
    ),
  );
}

// ... (class WordReminderApp dan sisa kode ke bawah biarkan sama persis)

class WordReminderApp extends StatelessWidget {
  const WordReminderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Word Reminder',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        primaryColor: const Color(0xFF0A0A5A),
        fontFamily: 'Roboto',
      ),
      home: const MainLayout(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  final List<Widget> _pages = [
    const HomeScreen(),
    const LibraryScreen(),
    const AddWordScreen(),
    const QuizScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final currentIndex = provider.currentTabIndex;

    return Scaffold(
      body: _pages[currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          provider.setTabIndex(index);
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF0A0A5A),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: currentIndex == 1 ? Colors.blue.shade50 : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(Icons.library_books),
            ),
            label: 'Library',
          ),
          const BottomNavigationBarItem(
            icon: CircleAvatar(backgroundColor: Color(0xFF0A0A5A), child: Icon(Icons.add, color: Colors.white)),
            label: 'Add',
          ),
          const BottomNavigationBarItem(icon: Icon(Icons.help_outline), label: 'Quiz'),
          const BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}