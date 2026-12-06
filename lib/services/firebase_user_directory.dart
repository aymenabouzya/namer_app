import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/managed_firebase_account.dart';

class FirebaseAccountDisabledException implements Exception {}

class FirebaseUserDirectory {
  FirebaseUserDirectory({FirebaseFirestore? firestore})
    : _users = (firestore ?? FirebaseFirestore.instance).collection('users');

  final CollectionReference<Map<String, dynamic>> _users;

  Future<String> ensureCurrentUser(User user, {required bool seller}) async {
    final uid = user.uid;
    final email = (user.email ?? '').trim().toLowerCase();
    final document = _users.doc(uid);
    final snapshot = await document.get();
    if (snapshot.exists) {
      final data = snapshot.data()!;
      if (data['active'] == false) throw FirebaseAccountDisabledException();
      return data['role'] as String? ?? 'client';
    }

    final role = _defaultRole(email, seller: seller);
    await document.set({
      'email': email,
      'role': role,
      'active': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return role;
  }

  Future<List<ManagedFirebaseAccount>> listAccounts() async {
    final snapshot = await _users.get();
    final accounts = snapshot.docs
        .map((document) => ManagedFirebaseAccount.fromMap(
              document.id,
              document.data(),
            ))
        .toList();
    accounts.sort((a, b) => a.email.compareTo(b.email));
    return accounts;
  }

  Future<void> setRole(String uid, String role) async {
    await _users.doc(uid).update({
      'role': role,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setActive(String uid, bool active) async {
    await _users.doc(uid).update({
      'active': active,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  String _defaultRole(String email, {required bool seller}) {
    if (email == 'tech@gmail.com') return 'admin';
    if (email == 'nike@gmail.com' || seller) return 'seller';
    return 'client';
  }
}
