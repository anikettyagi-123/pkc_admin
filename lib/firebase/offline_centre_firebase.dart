import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class OfflineCentreFirebase {
  OfflineCentreFirebase({FirebaseFirestore? firestore, FirebaseStorage? storage})
      : _db = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _db;
  final FirebaseStorage _storage;

  Future<String> uploadImage(File file, String centreId, String category) async {
    final ref = _storage.ref().child(
      'offline_centres/$centreId/$category/${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    final task = await ref.putFile(file);
    return task.ref.getDownloadURL();
  }

  Future<void> createCentre(String id, Map<String, dynamic> data) async {
    await _db.collection('offline_centres').doc(id).set({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateCentre(String id, Map<String, dynamic> data) async {
    await _db.collection('offline_centres').doc(id).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Map<String, dynamic>>> watchCentres() {
    return _db.collection('offline_centres').orderBy('createdAt', descending: true).snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => <String, dynamic>{'id': doc.id, ...doc.data()}).toList(),
    );
  }
}
