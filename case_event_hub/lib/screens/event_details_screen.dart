import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/registration_service.dart';
import '../theme/app_theme.dart';

Future<void> registerWithMessage(BuildContext context, String eventId) async {
  final messenger = ScaffoldMessenger.of(context);
  String text;
  try {
    text = await RegistrationService().register(eventId);
  } on FirebaseException catch (e) {
    text = e.message ?? e.code;
  }
  messenger.showSnackBar(SnackBar(content: Text(text)));
}

class EventDetailsScreen extends StatelessWidget {
  final String eventId;
  final Map<String, dynamic> event;

  const EventDetailsScreen(
      {super.key, required this.eventId, required this.event});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final date = (event['date'] as Timestamp).toDate();

    return Scaffold(
      appBar: AppBar(title: Text(event['title'])),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final canManage = event['hostId'] == uid ||
              snapshot.data!.data()?['role'] == 'admin';

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('${event['venue']} • ${date.toString().substring(0, 16)}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text(event['description']),
              const SizedBox(height: 16),
              _registerButton(),
              const SizedBox(height: 20),
              Text(canManage ? 'All applicants' : 'Approved participants',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              _participants(canManage),
            ],
          );
        },
      ),
    );
  }

  Widget _registerButton() {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: RegistrationService().mine(eventId),
      builder: (context, snapshot) {
        final status = snapshot.data?.data()?['status'];
        return FilledButton(
          onPressed: status == null
              ? () => registerWithMessage(context, eventId)
              : null,
          style: FilledButton.styleFrom(
            disabledBackgroundColor: status == 'approved'
                ? Colors.green.shade700
                : status == 'pending'
                    ? Colors.red.shade700
                    : null,
            disabledForegroundColor: status == null ? null : Colors.white,
          ),
          child: Text(status == 'approved'
              ? 'Registered'
              : status == 'pending'
                  ? 'Pending approval'
                  : 'Register Now'),
        );
      },
    );
  }

  Widget _participants(bool canManage) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: RegistrationService().participants(eventId, canManage),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Text('Could not load the list');
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) return const Text('No one yet');
        return Column(
          children: [
            for (final reg in docs) _tile(context, reg, canManage),
          ],
        );
      },
    );
  }

  Widget _tile(BuildContext context,
      QueryDocumentSnapshot<Map<String, dynamic>> reg, bool canManage) {
    final approved = reg.data()['status'] == 'approved';

    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      key: ValueKey(reg.id),
      future: RegistrationService().profile(reg.data()['userId']),
      builder: (context, snapshot) {
        final p = snapshot.data?.data();
        return Card(
          color: Colors.white,
          child: ListTile(
            leading: Icon(Icons.circle,
                color: approved ? Colors.green : Colors.red),
            title: Text(p?['name'] ?? '...'),
            subtitle:
                Text('${p?['rollNo'] ?? ''} • ${p?['department'] ?? ''}'),
            trailing: canManage ? _menu(context, reg.id, approved) : null,
          ),
        );
      },
    );
  }

  Widget _menu(BuildContext context, String regId, bool approved) {
    return PopupMenuButton<String>(
      onSelected: (action) async {
        final messenger = ScaffoldMessenger.of(context);
        final service = RegistrationService();
        if (action == 'approve') {
          final ok =
              await service.approve(regId, eventId, event['capacity']);
          if (!ok) {
            messenger.showSnackBar(
                const SnackBar(content: Text('Event is full')));
          }
        } else if (action == 'pending') {
          await service.setPending(regId);
        } else {
          await service.remove(regId);
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: approved ? 'pending' : 'approve',
          child: Text(approved ? 'Set to Pending' : 'Approve'),
        ),
        const PopupMenuItem(value: 'remove', child: Text('Remove')),
      ],
    );
  }
}