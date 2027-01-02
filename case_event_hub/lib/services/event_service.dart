import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EventService {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _events =>
      _db.collection('events');

  // activeEvents/{hostId} marks that a host already has an active event
  DocumentReference<Map<String, dynamic>> _slot(String uid) =>
      _db.collection('activeEvents').doc(uid);

  Stream<QuerySnapshot<Map<String, dynamic>>> all() => _events.snapshots();

  Future<void> create(Map<String, dynamic> data) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final user = await _db.collection('users').doc(uid).get();
    final isHost = user.data()?['role'] == 'host'; // admins have no limit

    if (isHost && (await _slot(uid).get()).exists) {
      throw Exception(
          'You already have an active event. Mark it as Done first.');
    }

    final event = _events.doc();
    final batch = _db.batch();
    batch.set(event, {
      ...data,
      'status': 'active',
      'isFeatured': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
    if (isHost) batch.set(_slot(uid), {'eventId': event.id});
    await batch.commit();
  }

  /// Changes an event's details. Status and featured stay as they are.
  Future<void> update(String eventId, Map<String, dynamic> data) =>
      _events.doc(eventId).update(data);

  /// Ends the event and lets its host create a new one.
  Future<void> markDone(String eventId, String hostId) =>
      _close(eventId, hostId, 'done');

  /// Soft delete: the event is hidden but its data is kept.
  Future<void> remove(String eventId, String hostId) =>
      _close(eventId, hostId, 'removed');

  Future<void> _close(String eventId, String hostId, String status) async {
    final slot = await _slot(hostId).get();
    final batch = _db.batch();
    batch.update(_events.doc(eventId), {'status': status});
    if (slot.data()?['eventId'] == eventId) batch.delete(slot.reference);
    await batch.commit();
  }

  Future<void> setFeatured(String id, bool value) =>
      _events.doc(id).update({'isFeatured': value});
}