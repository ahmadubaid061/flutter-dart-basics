import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/host_request_service.dart';
import '../theme/app_theme.dart';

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
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Dashboard'),
          bottom: const TabBar(
            labelColor: AppColors.lime,
            unselectedLabelColor: AppColors.sage,
            indicatorColor: AppColors.lime,
            tabs: [Tab(text: 'Host requests'), Tab(text: 'Admins')],
          ),
        ),
        body: TabBarView(children: [_requests(), _users()]),
      ),
    );
  }

  Future<void> _setAdmin(
      BuildContext context, String uid, bool makeAdmin) async {
    final messenger = ScaffoldMessenger.of(context);
    final db = FirebaseFirestore.instance;
    String text;
    try {
      var role = 'admin';
      if (!makeAdmin) {
        // An approved host goes back to being a host
        final request = await db.collection('hostRequests').doc(uid).get();
        role = request.data()?['status'] == 'approved' ? 'host' : 'user';
      }
      await db.collection('users').doc(uid).update({'role': role});
      text = makeAdmin ? 'Admin added' : 'Admin removed';
    } on FirebaseException catch (e) {
      text = e.message ?? e.code;
    }
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  Widget _users() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Could not load users'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final me = FirebaseAuth.instance.currentUser!.uid;
        int rank(QueryDocumentSnapshot<Map<String, dynamic>> d) =>
            d.data()['role'] == 'admin' ? 0 : 1;
        final users = snapshot.data!.docs.toList()
          ..sort((a, b) => rank(a) - rank(b));

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final u in users)
              Card(
                color: Colors.white,
                child: ListTile(
                  title: Text(u.data()['name'] ?? ''),
                  subtitle: Text(
                      '${u.data()['email']}\nRole: ${u.data()['role']}'),
                  // You can't change yourself or the main admin
                  trailing: u.id == me || u.data()['isMainAdmin'] == true
                      ? null
                      : TextButton(
                          onPressed: () => _setAdmin(
                              context, u.id, u.data()['role'] != 'admin'),
                          child: Text(u.data()['role'] == 'admin'
                              ? 'Remove admin'
                              : 'Make admin'),
                        ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _requests() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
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
    );
  }
}
