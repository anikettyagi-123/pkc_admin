import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Firebase data layer for PKC announcements.
///
/// Uses the existing `home_carousel` collection so these records remain
/// compatible with the planned student home carousel.
class AnnouncementFirebase {
  AnnouncementFirebase({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> get _announcements =>
      _firestore.collection('home_carousel');

  Future<List<Map<String, dynamic>>> getAnnouncements() async {
    final snapshot = await _announcements
        .where('type', isEqualTo: 'announcement')
        .get();

    final records = snapshot.docs
        .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
        .toList();

    records.sort((a, b) {
      final orderA = a['order'] is num ? (a['order'] as num).toInt() : 999999;
      final orderB = b['order'] is num ? (b['order'] as num).toInt() : 999999;
      final orderCompare = orderA.compareTo(orderB);
      if (orderCompare != 0) return orderCompare;

      final dateA = a['createdAt'];
      final dateB = b['createdAt'];
      if (dateA is Timestamp && dateB is Timestamp) {
        return dateB.compareTo(dateA);
      }
      return 0;
    });

    return records;
  }

  Future<String> saveAnnouncement({
    String? announcementId,
    required String title,
    required String description,
    required int order,
    required bool isActive,
    File? bannerImage,
  }) async {
    final cleanTitle = title.trim();
    final cleanDescription = description.trim();

    if (cleanTitle.isEmpty) {
      throw ArgumentError('Enter an announcement title.');
    }
    if (cleanDescription.isEmpty) {
      throw ArgumentError('Enter an announcement description.');
    }
    if (order < 1) {
      throw ArgumentError('Queue order must be 1 or greater.');
    }

    final isNew = announcementId == null || announcementId.isEmpty;
    final ref = isNew ? _announcements.doc() : _announcements.doc(announcementId);
    final oldSnapshot = isNew ? null : await ref.get();
    final oldData = oldSnapshot?.data() ?? <String, dynamic>{};

    String imageUrl = (oldData['imageUrl'] ?? '').toString();
    String imagePath = (oldData['imagePath'] ?? '').toString();
    Reference? uploadedRef;

    if (bannerImage == null && imageUrl.isEmpty) {
      throw ArgumentError('Choose a 16:9 banner image.');
    }

    try {
      if (bannerImage != null) {
        // Announcement banners are cropped and exported as JPEG by the
        // controller's image_cropper configuration.
        uploadedRef = _storage.ref().child(
          'home_carousel/announcement/${ref.id}/banner.jpg',
        );

        await uploadedRef.putFile(
          bannerImage,
          SettableMetadata(contentType: 'image/jpeg'),
        );

        imageUrl = await uploadedRef.getDownloadURL();
        imagePath = uploadedRef.fullPath;
      }

      // Keep only one active announcement at a time.
      if (isActive) {
        final active = await _announcements
            .where('type', isEqualTo: 'announcement')
            .where('isActive', isEqualTo: true)
            .get();

        final batch = _firestore.batch();
        for (final doc in active.docs) {
          if (doc.id != ref.id) {
            batch.update(doc.reference, {
              'isActive': false,
              'updatedAt': FieldValue.serverTimestamp(),
            });
          }
        }
        if (active.docs.any((doc) => doc.id != ref.id)) {
          await batch.commit();
        }
      }

      final payload = <String, dynamic>{
        'type': 'announcement',
        'title': cleanTitle,
        'description': cleanDescription,
        'imageUrl': imageUrl,
        'imagePath': imagePath,
        'order': order,
        'isActive': isActive,
        'schemaVersion': 1,
        'updatedAt': FieldValue.serverTimestamp(),
        if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      };

      await ref.set(payload, SetOptions(merge: true));

      if (bannerImage != null &&
          oldData['imagePath'] != null &&
          oldData['imagePath'].toString().isNotEmpty &&
          oldData['imagePath'].toString() != imagePath) {
        try {
          await _deleteStoragePath(oldData['imagePath'].toString());
        } catch (error) {
          // The new record is already saved; don't undo it for old-file cleanup.
          // ignore: avoid_print
          print('Could not delete previous announcement banner: $error');
        }
      }

      return ref.id;
    } catch (_) {
      if (uploadedRef != null) {
        try {
          await uploadedRef.delete();
        } catch (_) {
          // Preserve the original error.
        }
      }
      rethrow;
    }
  }

  Future<void> setAnnouncementActive(String id, bool value) async {
    final doc = await _announcements.doc(id).get();
    if (!doc.exists || doc.data()?['type'] != 'announcement') {
      throw StateError('Announcement no longer exists.');
    }

    if (value) {
      final active = await _announcements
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
    } else {
      await doc.reference.update({
        'isActive': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> deleteAnnouncement({
    required String id,
    String imagePath = '',
  }) async {
    await _announcements.doc(id).delete();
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
