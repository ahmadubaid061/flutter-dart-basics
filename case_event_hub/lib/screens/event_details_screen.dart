import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/event_service.dart';
import '../services/media_service.dart';
import '../services/registration_service.dart';
import '../theme/app_theme.dart';
import 'auth_screen.dart';
import 'create_event_screen.dart';
import 'video_screen.dart';

Future<void> registerWithMessage(BuildContext context, String eventId) async {
  // Visitors must log in or sign up first
  if (FirebaseAuth.instance.currentUser == null) {
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => const AuthScreen()));
    return;
  }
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
    // Rebuilds the page if a visitor logs in from here
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, auth) => _page(context, auth.data?.uid),
    );
  }

  Widget _page(BuildContext context, String? uid) {
    final date = (event['date'] as Timestamp).toDate();
    final bannerUrl = event['bannerUrl'] as String?;

    return Scaffold(
      appBar: AppBar(title: Text(event['title'])),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: uid == null
            ? null
            : FirebaseFirestore.instance
                .collection('users')
                .doc(uid)
                .snapshots(),
        builder: (context, snapshot) {
          if (uid != null && !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final canManage = uid != null &&
              (event['hostId'] == uid ||
                  snapshot.data?.data()?['role'] == 'admin');

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (bannerUrl != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    bannerUrl,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox(),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              Text('${event['venue']} • ${date.toString().substring(0, 16)}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text(event['description']),
              const SizedBox(height: 16),
              if (event['status'] == 'active') _registerButton(context, uid),
              if (event['status'] == 'done')
                _Gallery(eventId: eventId, canManage: canManage),
              if (canManage && event['status'] == 'active') ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _edit(context),
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit Event'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _markDone(context),
                  icon: const Icon(Icons.task_alt),
                  label: const Text('Mark as Done'),
                ),
              ],
              if (canManage) ...[
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => _delete(context),
                  style: TextButton.styleFrom(
                      foregroundColor: Colors.red.shade700),
                  icon: const Icon(Icons.delete_forever),
                  label: const Text('Delete Event'),
                ),
              ],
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

  Future<void> _edit(BuildContext context) async {
    final navigator = Navigator.of(context);
    final updated = await navigator.push<Map<String, dynamic>>(
      MaterialPageRoute(
          builder: (_) => CreateEventScreen(eventId: eventId, event: event)),
    );
    if (updated == null) return; // went back without saving

    // Reload this page with the new details
    navigator.pushReplacement(MaterialPageRoute(
        builder: (_) =>
            EventDetailsScreen(eventId: eventId, event: updated)));
  }

  Future<void> _delete(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this event?'),
        content: const Text(
            'It will disappear from the app, including Archives.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await EventService().remove(eventId, event['hostId']);
      navigator.pop();
      messenger
          .showSnackBar(const SnackBar(content: Text('Event deleted')));
    } on FirebaseException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message ?? e.code)));
    }
  }

  Future<void> _markDone(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Mark as Done?'),
        content: const Text(
            'The event will leave the Events page. This cannot be undone here.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Mark as Done')),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await EventService().markDone(eventId, event['hostId']);
      navigator.pop();
      messenger.showSnackBar(
          const SnackBar(content: Text('Event marked as Done')));
    } on FirebaseException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message ?? e.code)));
    }
  }

  Widget _registerButton(BuildContext context, String? uid) {
    if (uid == null) {
      return FilledButton(
        onPressed: () => registerWithMessage(context, eventId),
        child: const Text('Register Now'),
      );
    }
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
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${p?['rollNo'] ?? ''} • ${p?['department'] ?? ''}'),
                if (canManage) _phone(reg.id),
              ],
            ),
            trailing: canManage ? _menu(context, reg.id, approved) : null,
          ),
        );
      },
    );
  }

  Widget _phone(String regId) {
    return FutureBuilder<String?>(
      future: RegistrationService().phone(regId),
      builder: (context, snapshot) =>
          SelectableText(snapshot.data ?? 'No phone number'),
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

class _Gallery extends StatefulWidget {
  final String eventId;
  final bool canManage;

  const _Gallery({required this.eventId, required this.canManage});

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  bool _uploading = false;

  void _message(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));

  Future<void> _upload(bool isVideo) async {
    setState(() => _uploading = true);
    try {
      final added =
          await MediaService().upload(widget.eventId, isVideo: isVideo);
      if (mounted && added) _message('Added to memories');
    } catch (e) {
      if (mounted) _message('Upload failed: $e');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _remove(String mediaId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove from memories?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Remove')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await MediaService().remove(mediaId);
    } on FirebaseException catch (e) {
      if (mounted) _message(e.message ?? e.code);
    }
  }

  void _open(String url, bool isVideo) {
    if (isVideo) {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => VideoScreen(url: url)));
      return;
    }
    showDialog<void>(
      context: context,
      builder: (_) =>
          Dialog(child: InteractiveViewer(child: Image.network(url))),
    );
  }

  Widget _item(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final url = doc.data()['url'] as String;
    final isVideo = doc.data()['type'] == 'video';

    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onTap: () => _open(url, isVideo),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: isVideo
                ? Container(
                    color: AppColors.darkGreen,
                    child: const Icon(Icons.play_circle,
                        size: 48, color: AppColors.lime),
                  )
                : Image.network(url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const Icon(Icons.broken_image)),
          ),
        ),
        if (widget.canManage)
          Positioned(
            top: 0,
            right: 0,
            child: IconButton.filledTonal(
              tooltip: 'Remove',
              iconSize: 18,
              onPressed: () => _remove(doc.id),
              icon: const Icon(Icons.delete),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Memories',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (widget.canManage) ...[
          if (_uploading)
            const LinearProgressIndicator()
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _upload(false),
                    icon: const Icon(Icons.add_photo_alternate),
                    label: const Text('Add photo'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _upload(true),
                    icon: const Icon(Icons.video_call),
                    label: const Text('Add video'),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 8),
        ],
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: MediaService().forEvent(widget.eventId),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text('Could not load the memories');
            }
            final docs = snapshot.data?.docs ?? [];
            if (docs.isEmpty) return const Text('No photos or videos yet');
            return GridView.count(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [for (final doc in docs) _item(doc)],
            );
          },
        ),
      ],
    );
  }
}
