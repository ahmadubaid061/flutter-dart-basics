import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/event_service.dart';
import '../theme/app_theme.dart';
import 'auth_screen.dart';
import 'create_event_screen.dart';
import 'event_details_screen.dart';

// Country code then number, digits only. Example: 923001234567
const _whatsAppNumber = '923428994095';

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
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _createEvent(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Create Event'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _contact(context),
                  icon: const Icon(Icons.chat),
                  label: const Text('Contact'),
                ),
              ),
            ],
          ),
          _featured(),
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
                ? 'Browse events freely. Log in to register.'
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

  Future<void> _contact(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    void show(String text) =>
        messenger.showSnackBar(SnackBar(content: Text(text)));

    if (!RegExp(r'^[1-9][0-9]{7,14}$').hasMatch(_whatsAppNumber)) {
      show('WhatsApp number is not set correctly: $_whatsAppNumber');
      return;
    }
    try {
      final opened = await launchUrl(
          Uri.parse('https://wa.me/$_whatsAppNumber'),
          mode: LaunchMode.externalApplication);
      if (!opened) show('Could not open WhatsApp');
    } catch (e) {
      show('Could not open WhatsApp: $e');
    }
  }

  Future<void> _createEvent(BuildContext context) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (user == null) {
      navigator.push(MaterialPageRoute(builder: (_) => const AuthScreen()));
      return;
    }
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .get();
    final role = doc.data()?['role'];
    if (role == 'host' || role == 'admin') {
      navigator.push(
          MaterialPageRoute(builder: (_) => const CreateEventScreen()));
    } else {
      messenger.showSnackBar(const SnackBar(
          content: Text('Request host access from your Profile first')));
    }
  }

  // Hidden when there are no featured events
  Widget _featured() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: EventService().all(),
      builder: (context, snapshot) {
        final events = (snapshot.data?.docs ?? [])
            .where((d) =>
                d.data()['status'] == 'active' &&
                d.data()['isFeatured'] == true)
            .toList();
        if (events.isEmpty) return const SizedBox();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const Text(
              'Featured events',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 8),
            for (final doc in events) _featuredCard(context, doc),
          ],
        );
      },
    );
  }

  Widget _featuredCard(BuildContext context,
      QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final event = doc.data();
    final url = event['bannerUrl'] as String?;
    final date = (event['date'] as Timestamp).toDate();
    const fallback =
        Icon(Icons.celebration, size: 40, color: AppColors.orange);

    return Card(
      color: Colors.white,
      child: ListTile(
        leading: SizedBox(
          width: 56,
          height: 56,
          child: url == null
              ? fallback
              : Image.network(url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => fallback),
        ),
        title: Text(event['title']),
        subtitle: Text(
            '${event['venue']}\n${date.toString().substring(0, 16)}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                EventDetailsScreen(eventId: doc.id, event: event),
          ),
        ),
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