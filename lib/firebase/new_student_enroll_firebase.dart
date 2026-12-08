import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

class StudentEnrollmentFirebase {
  StudentEnrollmentFirebase({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Stream<QuerySnapshot<Map<String, dynamic>>> watchActiveCentres() =>
      _db.collection('offline_centres').where('isActive', isEqualTo: true).snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> watchActiveVouchers() =>
      _db.collection('fee_discount_vouchers')
          .where('status', isEqualTo: 'active')
          .snapshots();

  Future<Map<String, dynamic>?> getActiveVoucher(String id) async {
    final snap = await _db.collection('fee_discount_vouchers').doc(id).get();
    final data = snap.data();
    if (!snap.exists || data == null || data['status'] != 'active') return null;
    return data;
  }

  Future<Map<String, dynamic>?> getCentre(String id) async {
    final snap = await _db.collection('offline_centres').doc(id).get();
    return snap.data();
  }

  Future<String> createStudent(Map<String, dynamic> data) async {
    final random = Random.secure();
    for (var attempt = 0; attempt < 40; attempt++) {
      final id = 'PKC-${10000 + random.nextInt(90000)}';
      final ref = _db.collection('students').doc(id);
      final created = await _db.runTransaction<bool>((tx) async {
        final old = await tx.get(ref);
        if (old.exists) return false;
        tx.set(ref, {
          ...data,
          'studentId': id,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        return true;
      });
      if (created) return id;
    }
    throw StateError('Could not generate a unique student ID. Please retry.');
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchStudents() =>
      _db.collection('students').orderBy('createdAt', descending: true).snapshots();

  Future<void> updateStudent(String id, Map<String, dynamic> data) =>
      _db.collection('students').doc(id).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
}
