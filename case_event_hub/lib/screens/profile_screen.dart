import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/host_request_service.dart';
import 'admin_screen.dart';

class ProfileScreen extends StatelessWidget {
  final User user;
  final VoidCallback onLogout;

  const ProfileScreen({super.key, required this.user, required this.onLogout});

  Future<void> _askReason(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    var reason = '';
    final send = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Request Host Access'),
        content: TextField(
          maxLines: 3,
          onChanged: (value) => reason = value,
          decoration: const InputDecoration(
              labelText: 'Why do you want to host?'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Send')),
        ],
      ),
    );
    if (send != true) return;

    String text = 'Request sent to the admin';
    if (reason.trim().isEmpty) {
      text = 'Please write a reason';
    } else {
      try {
        await HostRequestService().send(reason.trim());
      } on FirebaseException catch (e) {
        text = e.message ?? e.code;
      }
    }
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _editProfile(
      BuildContext context, Map<String, dynamic> data) async {
    final messenger = ScaffoldMessenger.of(context);
    final formKey = GlobalKey<FormState>();
    final values = <String, String>{
      'name': data['name'] ?? '',
      'rollNo': data['rollNo'] ?? '',
      'department': data['department'] ?? '',
      'phone': data['phone'] ?? '',
    };

    Widget field(String key, String label) => TextFormField(
          initialValue: values[key],
          decoration: InputDecoration(labelText: label),
          onChanged: (v) => values[key] = v,
          validator: (v) =>
              v == null || v.trim().isEmpty ? '$label is required' : null,
        );

    final save = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                field('name', 'Name'),
                field('rollNo', 'Roll No'),
                field('department', 'Department'),
                field('phone', 'Phone (WhatsApp)'),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Save')),
        ],
      ),
    );
    if (save != true) return;

    final details = values.map((key, v) => MapEntry(key, v.trim()));
    String text = 'Profile updated';
    try {
      final db = FirebaseFirestore.instance;
      // Order matters: the rules check profiles against the saved user
      await db.collection('users').doc(user.uid).update(details);
      // The public copy shown in participant lists
      // (the phone number is left out, because profiles are public)
      await db
          .collection('profiles')
          .doc(user.uid)
          .set({...details}..remove('phone'));
    } on FirebaseException catch (e) {
      text = e.message ?? e.code;
    }
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  Widget _hostSection() {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: HostRequestService().mine(user.uid),
      builder: (context, snapshot) {
        final status = snapshot.data?.data()?['status'];
        if (status == 'pending') {
          return const FilledButton(
              onPressed: null, child: Text('Host request pending'));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (status == 'rejected')
              const Text('Your last request was rejected',
                  textAlign: TextAlign.center),
            OutlinedButton.icon(
              onPressed: () => _askReason(context),
              icon: const Icon(Icons.how_to_reg),
              label: const Text('Request Host Access'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          final data = snapshot.data?.data();
          final role = data?['role'];
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const CircleAvatar(
                  radius: 45, child: Icon(Icons.person, size: 45)),
              const SizedBox(height: 16),
              for (final line in [
                data?['name'] ?? '',
                data?['rollNo'] ?? '',
                data?['department'] ?? '',
                data?['phone'] ?? '',
                user.email ?? '',
                'Role: ${role ?? ''}',
              ])
                Text('$line', textAlign: TextAlign.center),
              const SizedBox(height: 24),
              if (data != null) ...[
                OutlinedButton.icon(
                  onPressed: () => _editProfile(context, data),
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit Profile'),
                ),
                const SizedBox(height: 12),
              ],
              if (role == 'user') _hostSection(),
              if (role == 'admin')
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AdminScreen())),
                  icon: const Icon(Icons.admin_panel_settings),
                  label: const Text('Admin Dashboard'),
                ),
              const SizedBox(height: 12),
              FilledButton(onPressed: onLogout, child: const Text('Logout')),
            ],
          );
        },
      ),
    );
  }
}
