import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../services/host_request_service.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  Future<void> _review(BuildContext context, String uid, bool approve) async {
    final messenger = ScaffoldMessenger.of(context);
    String text;
    try {
      await HostRequestService().review(uid, approve);
      text = approve ? 'Host approved' : 'Request rejected';
    } on FirebaseException catch (e) {
      text = e.message ?? e.code;
    }
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: HostRequestService().pending(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load requests'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final requests = snapshot.data!.docs;
          if (requests.isEmpty) {
            return const Center(child: Text('No pending host requests'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final r in requests)
                Card(
                  color: Colors.white,
                  child: ListTile(
                    title: Text(r.data()['name']),
                    subtitle: Text(
                        '${r.data()['rollNo']} • ${r.data()['department']}\n'
                        '${r.data()['reason']}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Approve',
                          icon: const Icon(Icons.check_circle,
                              color: Colors.green),
                          onPressed: () => _review(context, r.id, true),
                        ),
                        IconButton(
                          tooltip: 'Reject',
                          icon: const Icon(Icons.cancel, color: Colors.red),
                          onPressed: () => _review(context, r.id, false),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
