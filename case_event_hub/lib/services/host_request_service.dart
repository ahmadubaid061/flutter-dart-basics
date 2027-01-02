import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HostRequestService {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _requests =>
      _db.collection('hostRequests');

  // One request per user: the document ID is the user ID
  Stream<DocumentSnapshot<Map<String, dynamic>>> mine(String uid) =>
      _requests.doc(uid).snapshots();

  Future<void> send(String reason) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final user = (await _db.collection('users').doc(uid).get()).data()!;
    await _requests.doc(uid).set({
      'userId': uid,
      'name': user['name'],
      'rollNo': user['rollNo'],
      'department': user['department'],
      'reason': reason,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> pending() =>
      _requests.where('status', isEqualTo: 'pending').snapshots();

  Future<void> review(String uid, bool approve) async {
    final userRef = _db.collection('users').doc(uid);
    final role = (await userRef.get()).data()?['role'];
    final batch = _db.batch();
    batch.update(_requests.doc(uid),
        {'status': approve ? 'approved' : 'rejected'});
    if (approve && role == 'user') {
      batch.update(userRef, {'role': 'host'});
    }
    await batch.commit();
  }
}
