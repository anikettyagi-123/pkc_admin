import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Firebase data layer for PKC home carousel announcements, teachers and toppers.
class CarouselFirebase {
  CarouselFirebase({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> get _carousel =>
      _firestore.collection('home_carousel');

  Future<List<Map<String, dynamic>>> getItems({String? type}) async {
    Query<Map<String, dynamic>> query = _carousel;
    if (type != null && type.isNotEmpty) {
      query = query.where('type', isEqualTo: type);
    }
    final snapshot = await query.get();
    final records = snapshot.docs
        .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
        .toList();
    records.sort((a, b) {
      final int orderA = a['order'] is num ? (a['order'] as num).toInt() : 999999;
      final int orderB = b['order'] is num ? (b['order'] as num).toInt() : 999999;
      final orderCompare = orderA.compareTo(orderB);
      if (orderCompare != 0) return orderCompare;
      final dynamic dateA = a['createdAt'];
      final dynamic dateB = b['createdAt'];
      if (dateA is Timestamp && dateB is Timestamp) {
        return dateB.compareTo(dateA);
      }
      return 0;
    });
    return records;
  }

  Future<String> saveItem({
    String? itemId,
    required String type,
    required Map<String, dynamic> data,
    File? image,
    bool replaceActiveAnnouncement = false,
  }) async {
    if (!const ['announcement', 'teacher', 'topper'].contains(type)) {
      throw ArgumentError('Unsupported carousel content type.');
    }
    final ref = itemId == null || itemId.isEmpty ? _carousel.doc() : _carousel.doc(itemId);
    final oldSnapshot = itemId == null || itemId.isEmpty ? null : await ref.get();
    final oldData = oldSnapshot?.data() ?? <String, dynamic>{};
    String imageUrl = (oldData['imageUrl'] ?? '').toString();
    String imagePath = (oldData['imagePath'] ?? '').toString();
    Reference? newImageRef;

    try {
      if (image != null) {
        final extension = type == 'teacher' ? 'png' : 'jpg';
        newImageRef = _storage.ref().child(
          'home_carousel/$type/${ref.id}/banner.$extension',
        );
        await newImageRef.putFile(
          image,
          SettableMetadata(
            contentType: type == 'teacher' ? 'image/png' : 'image/jpeg',
          ),
        );
        imageUrl = await newImageRef.getDownloadURL();
        imagePath = newImageRef.fullPath;
      } else if (imageUrl.isEmpty) {
        throw ArgumentError('Choose an image before saving.');
      }

      if (type == 'announcement' && replaceActiveAnnouncement) {
        final existing = await _carousel
            .where('type', isEqualTo: 'announcement')
            .where('isActive', isEqualTo: true)
            .get();
        final batch = _firestore.batch();
        for (final doc in existing.docs) {
          if (doc.id != ref.id) {
            batch.update(doc.reference, {
              'isActive': false,
              'updatedAt': FieldValue.serverTimestamp(),
            });
          }
        }
        if (existing.docs.isNotEmpty) await batch.commit();
      }

      final payload = <String, dynamic>{
        ...data,
        'type': type,
        'imageUrl': imageUrl,
        'imagePath': imagePath,
        'updatedAt': FieldValue.serverTimestamp(),
        if (oldSnapshot == null || !oldSnapshot.exists)
          'createdAt': FieldValue.serverTimestamp(),
        'schemaVersion': 1,
      };
      await ref.set(payload, SetOptions(merge: true));

      if (image != null && oldData['imagePath'] != null &&
          oldData['imagePath'].toString().isNotEmpty &&
          oldData['imagePath'].toString() != imagePath) {
        try {
          await _deleteStoragePath(oldData['imagePath'].toString());
        } catch (cleanupError) {
          // The Firestore record already points to the new image. Do not roll
          // back the successful save if removal of the old object fails.
          // The stale object can be cleaned up from Firebase Storage later.
          // ignore: avoid_print
          print('Could not remove previous carousel image: $cleanupError');
        }
      }
      return ref.id;
    } catch (_) {
      if (newImageRef != null) {
        try {
          await newImageRef.delete();
        } catch (_) {}
      }
      rethrow;
    }
  }

  Future<void> updateActive(String id, bool value) async {
    final doc = await _carousel.doc(id).get();
    if (!doc.exists) throw StateError('Carousel item no longer exists.');
    final data = doc.data() ?? <String, dynamic>{};
    if (data['type'] == 'announcement' && value) {
      final active = await _carousel
          .where('type', isEqualTo: 'announcement')
          .where('isActive', isEqualTo: true)
          .get();
      final batch = _firestore.batch();
      for (final item in active.docs) {
        if (item.id != id) {
          batch.update(item.reference, {
            'isActive': false,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }
      batch.update(doc.reference, {
        'isActive': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await batch.commit();
      return;
    }
    await doc.reference.update({
      'isActive': value,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteItem(String id, {String imagePath = ''}) async {
    await _carousel.doc(id).delete();
    await _deleteStoragePath(imagePath);
  }

  Future<void> _deleteStoragePath(String path) async {
    if (path.trim().isEmpty) return;
    try {
      await _storage.ref().child(path).delete();
    } on FirebaseException catch (error) {
      if (error.code != 'object-not-found') rethrow;
    }
  }
}
