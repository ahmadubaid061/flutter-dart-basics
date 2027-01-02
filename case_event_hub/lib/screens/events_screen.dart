import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/event_service.dart';
import '../theme/app_theme.dart';
import 'create_event_screen.dart';
import 'event_details_screen.dart';

class EventsScreen extends StatelessWidget {
  final User user;

  const EventsScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, userSnapshot) {
        final role = userSnapshot.data?.data()?['role'];
        return Scaffold(
          appBar: AppBar(title: const Text('Events')),
          floatingActionButton: role == 'admin' || role == 'host'
              ? FloatingActionButton.extended(
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const CreateEventScreen())),
                  icon: const Icon(Icons.add),
                  label: const Text('Create'),
                )
              : null,
          body: _list(role == 'admin'),
        );
      },
    );
  }

  Widget _list(bool isAdmin) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: EventService().all(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Could not load events'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final events = snapshot.data!.docs
            .where((d) => d.data()['status'] == 'active')
            .toList();
        events.sort((a, b) {
          final fa = a.data()['isFeatured'] == true ? 1 : 0;
          final fb = b.data()['isFeatured'] == true ? 1 : 0;
          if (fa != fb) return fb - fa;
          final ta = a.data()['createdAt'] as Timestamp? ?? Timestamp.now();
          final tb = b.data()['createdAt'] as Timestamp? ?? Timestamp.now();
          return tb.compareTo(ta);
        });
        if (events.isEmpty) {
          return const Center(child: Text('No events yet'));
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          itemCount: events.length,
          itemBuilder: (context, i) => _card(context, events[i], isAdmin),
        );
      },
    );
  }

  Widget _card(BuildContext context,
      QueryDocumentSnapshot<Map<String, dynamic>> doc, bool isAdmin) {
    final event = doc.data();
    final featured = event['isFeatured'] == true;
    final date = (event['date'] as Timestamp).toDate();

    return Card(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 110,
            color: AppColors.darkGreen,
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    event['title'],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.lime),
                  ),
                ),
                const Icon(Icons.celebration,
                    size: 56, color: AppColors.orange),
              ],
            ),
          ),
          ListTile(
            title: Text(event['venue']),
            subtitle: Text(date.toString().substring(0, 16)),
            trailing: isAdmin
                ? IconButton(
                    tooltip: 'Feature',
                    icon: Icon(featured ? Icons.star : Icons.star_border,
                        color: AppColors.orange),
                    onPressed: () =>
                        EventService().setFeatured(doc.id, !featured),
                  )
                : featured
                    ? const Icon(Icons.star, color: AppColors.orange)
                    : null,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => registerWithMessage(context, doc.id),
                    child: const Text('Register Now'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EventDetailsScreen(
                            eventId: doc.id, event: event),
                      ),
                    ),
                    child: const Text('Explore'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}