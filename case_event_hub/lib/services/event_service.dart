import 'package:cloud_firestore/cloud_firestore.dart';

class EventService {
  final _events = FirebaseFirestore.instance.collection('events');

  Stream<QuerySnapshot<Map<String, dynamic>>> all() => _events.snapshots();

  Future<void> create(Map<String, dynamic> data) => _events.add({
        ...data,
        'status': 'active',
        'isFeatured': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

  Future<void> setFeatured(String id, bool value) =>
      _events.doc(id).update({'isFeatured': value});
}
