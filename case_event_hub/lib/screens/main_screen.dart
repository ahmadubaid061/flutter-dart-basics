import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import 'auth_screen.dart';
import 'events_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;

  void _select(int index, User? user) {
    // Only the Profile tab needs an account
    if (index == 2 && user == null) {
      _login();
      return;
    }
    setState(() => _index = index);
  }

  void _login() {
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => const AuthScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data;
        final index = user == null && _index == 2 ? 0 : _index;

        return Scaffold(
          body: switch (index) {
            1 => EventsScreen(user: user),
            2 => ProfileScreen(
                user: user!,
                onLogout: () {
                  setState(() => _index = 0);
                  AuthService().logout();
                },
              ),
            _ => HomeScreen(
                user: user,
                onMainAction: () =>
                    user == null ? _login() : _select(1, user)),
          },
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: index,
            onTap: (i) => _select(i, user),
            items: const [
              BottomNavigationBarItem(
                  icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.event), label: 'Events'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.person), label: 'Profile'),
            ],
          ),
        );
      },
    );
  }
}