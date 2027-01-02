import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import 'auth_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CASE EventHub')),
      body: Center(
        child: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            final user = snapshot.data;
            if (user == null) {
              return FilledButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const AuthScreen())),
                child: const Text('Login / Sign Up'),
              );
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Logged in as ${user.email}'),
                TextButton(
                    onPressed: AuthService().logout,
                    child: const Text('Logout')),
              ],
            );
          },
        ),
      ),
    );
  }
}