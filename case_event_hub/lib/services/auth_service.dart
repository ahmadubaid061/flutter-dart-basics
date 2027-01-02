import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _users = FirebaseFirestore.instance.collection('users');

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required String rollNo,
    required String department,
    required String phone,
  }) async {
    final result = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    try {
      await _users.doc(result.user!.uid).set({
        'name': name,
        'email': email,
        'rollNo': rollNo,
        'department': department,
        'phone': phone,
        'role': 'user',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      await result.user!.delete(); // no account without a profile
      rethrow;
    }
  }

  Future<void> login(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> logout() => _auth.signOut();
}
