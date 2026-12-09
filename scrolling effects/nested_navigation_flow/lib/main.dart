import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MainShell(),
    );
  }
}

// The outer screen: holds the bottom bar and the two tabs
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps BOTH tabs alive, so each remembers its pages
      body: IndexedStack(
        index: currentIndex,
        children: const [
          TabNavigator(name: 'Home', color: Colors.blue),
          TabNavigator(name: 'Profile', color: Colors.green),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) => setState(() => currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

// A tab with its OWN Navigator (its own page stack)
class TabNavigator extends StatelessWidget {
  final String name;
  final Color color;

  const TabNavigator({super.key, required this.name, required this.color});

  @override
  Widget build(BuildContext context) {
    return Navigator(
      // The first page shown inside this tab
      onGenerateRoute: (settings) {
        return MaterialPageRoute(
          builder: (_) => LevelPage(name: name, color: color, level: 1),
        );
      },
    );
  }
}

// A simple page that can open another page of the next level
class LevelPage extends StatelessWidget {
  final String name;
  final Color color;
  final int level;

  const LevelPage({
    super.key,
    required this.name,
    required this.color,
    required this.level,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$name - Page $level'),
        backgroundColor: color,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('$name tab, level $level', style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Navigator.of(context) finds the NEAREST navigator,
                // which is this tab's navigator, not the app's main one
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        LevelPage(name: name, color: color, level: level + 1),
                  ),
                );
              },
              child: const Text('Go deeper'),
            ),
          ],
        ),
      ),
    );
  }
}