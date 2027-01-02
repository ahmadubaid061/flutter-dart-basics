import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RegistrationService {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _regs =>
      _db.collection('registrations');
  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  Stream<DocumentSnapshot<Map<String, dynamic>>> mine(String eventId) =>
      _regs.doc('${eventId}_$_uid').snapshots();

  Future<String> register(String eventId) async {
    final ref = _regs.doc('${eventId}_$_uid'); // one per user per event
    if ((await ref.get()).exists) return 'You have already applied';

    // Copy only the details others may see (no email)
    final user = (await _db.collection('users').doc(_uid).get()).data()!;
    await _db.collection('profiles').doc(_uid).set({
      'name': user['name'],
      'rollNo': user['rollNo'],
      'department': user['department'],
    });
    await ref.set({
      'eventId': eventId,
      'userId': _uid,
      'status': 'pending',
      'registeredAt': FieldValue.serverTimestamp(),
    });
    return 'Applied. Pay the host to get approved.';
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> participants(
      String eventId, bool all) {
    var query = _regs.where('eventId', isEqualTo: eventId);
    if (!all) query = query.where('status', isEqualTo: 'approved');
    return query.snapshots();
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> profile(String uid) =>
      _db.collection('profiles').doc(uid).get();

  /// Returns false if the event is full.
  Future<bool> approve(String regId, String eventId, int? capacity) async {
    if (capacity != null) {
      final approved = await _regs
          .where('eventId', isEqualTo: eventId)
          .where('status', isEqualTo: 'approved')
          .get();
      if (approved.size >= capacity) return false;
    }
    await _regs.doc(regId).update(
        {'status': 'approved', 'approvedAt': FieldValue.serverTimestamp()});
    return true;
  }

  Future<void> setPending(String regId) =>
      _regs.doc(regId).update({'status': 'pending', 'approvedAt': null});

  Future<void> remove(String regId) => _regs.doc(regId).delete();
}
