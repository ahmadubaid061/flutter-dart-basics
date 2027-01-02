import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  final User? user;
  final VoidCallback onMainAction;

  const HomeScreen(
      {super.key, required this.user, required this.onMainAction});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CASE EventHub')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _banner(context),
          const SizedBox(height: 20),
          const Text(
            'Why CASE EventHub?',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 8),
          _info(Icons.event, 'Discover events',
              'Find campus events in one place.'),
          _info(Icons.touch_app, 'One-click registration',
              'Enter your details once, then just tap Register.'),
          _info(Icons.photo_library, 'Relive memories',
              'See photos and videos from past events.'),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.lime,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'How it works\n\n'
              '1. Create your account\n'
              '2. Tap Register on an event\n'
              '3. Pay the host and get approved',
              style: TextStyle(
                color: AppColors.darkGreen,
                fontSize: 15,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

Widget _banner(BuildContext context) {
  return Container(
    constraints: BoxConstraints(
      minHeight: MediaQuery.sizeOf(context).height * 0.36,
    ),
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: AppColors.darkGreen,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.celebration, color: AppColors.orange, size: 44),
          const SizedBox(height: 12),
          const Text(
            'Your campus events, one tap away',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.lime,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            user == null
                ? 'Login to view event details and register.'
                : 'Welcome back! See what is coming up.',
            style: const TextStyle(color: AppColors.mint),
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.lime,
              foregroundColor: AppColors.darkGreen,
            ),
            onPressed: onMainAction,
            child: Text(user == null ? 'Login / Sign Up' : 'Browse Events'),
          ),
        ],
      ),
    );
  }

  Widget _info(IconData icon, String title, String text) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: AppColors.darkGreen),
        title: Text(title),
        subtitle: Text(text),
      ),
    );
  }
  
}