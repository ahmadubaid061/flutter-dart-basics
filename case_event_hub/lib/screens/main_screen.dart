import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import 'auth_screen.dart';
import 'home_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;

  void _select(int index, User? user) {
    // Events and Profile need an account
    if (index != 0 && user == null) {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const AuthScreen()));
      return;
    }
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data;
        final index = user == null ? 0 : _index;

        return Scaffold(
          body: switch (index) {
            1 => _events(),
            2 => _profile(user!),
            _ => HomeScreen(
                user: user, onMainAction: () => _select(1, user)),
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

  // Temporary: real events come next
  Widget _events() {
    return Scaffold(
      appBar: AppBar(title: const Text('Events')),
      body: const Center(child: Text('Events are coming next')),
    );
  }

  Widget _profile(User user) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          final data = snapshot.data?.data();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const CircleAvatar(
                  radius: 45, child: Icon(Icons.person, size: 45)),
              const SizedBox(height: 16),
              Text(data?['name'] ?? '', textAlign: TextAlign.center),
              Text(data?['rollNo'] ?? '', textAlign: TextAlign.center),
              Text(data?['department'] ?? '', textAlign: TextAlign.center),
              Text(user.email ?? '', textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () {
                  setState(() => _index = 0);
                  AuthService().logout();
                },
                child: const Text('Logout'),
              ),
            ],
          );
        },
      ),
    );
  }
}