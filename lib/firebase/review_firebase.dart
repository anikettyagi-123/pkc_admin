import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Firebase data layer for PKC student testimonials.
///
/// Firestore: student_reviews
/// Storage: student_reviews/{programId}/{reviewId}/portrait.{extension}
///
/// Classes 11th and 12th are stored separately for Science and Commerce.
class StudentReviewFirebase {
  StudentReviewFirebase({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> get _reviews =>
      _firestore.collection('student_reviews');

  static const List<String> classOptions = <String>[
    '8th', '9th', '10th', '11th', '12th',
  ];
  static const List<String> streamOptions = <String>['Science', 'Commerce'];

  String programId(String className, {String? stream}) {
    final bool senior = className == '11th' || className == '12th';
    if (senior && (stream == null || stream.trim().isEmpty)) {
      throw ArgumentError('Select a stream for Class $className.');
    }
    final String base = 'class_${className.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}';
    return senior ? '${base}_${stream!.toLowerCase()}' : base;
  }

  String programTitle(String className, {String? stream}) {
    return (className == '11th' || className == '12th')
        ? 'Class $className • $stream'
        : 'Class $className';
  }

  Future<List<Map<String, dynamic>>> getReviews(String programId) async {
    final snapshot = await _reviews
        .where('programId', isEqualTo: programId)
        .get();
    final records = snapshot.docs
        .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
        .toList();
    records.sort((a, b) {
      final int ao = a['sortOrder'] is num ? (a['sortOrder'] as num).toInt() : 999;
      final int bo = b['sortOrder'] is num ? (b['sortOrder'] as num).toInt() : 999;
      return ao.compareTo(bo);
    });
    return records;
  }

  Future<String> saveReview({
    String? reviewId,
    required String programId,
    required String programTitle,
    required String classId,
    String? stream,
    required String studentName,
    required String reviewText,
    required bool isActive,
    required int sortOrder,
    File? portrait,
    String existingImageUrl = '',
    String existingImagePath = '',
  }) async {
    final String cleanName = studentName.trim();
    final String cleanReview = reviewText.trim();
    if (cleanName.isEmpty) throw ArgumentError('Enter the student name.');
    if (cleanReview.isEmpty) throw ArgumentError('Enter the student review.');
    if (portrait == null && existingImageUrl.isEmpty) {
      throw ArgumentError('Choose a student portrait.');
    }
    if (sortOrder < 1 || sortOrder > 3) {
      throw ArgumentError('Review order must be between 1 and 3.');
    }

    final DocumentReference<Map<String, dynamic>> ref =
    reviewId == null ? _reviews.doc() : _reviews.doc(reviewId);
    Reference? uploadedRef;
    String imageUrl = existingImageUrl;
    String imagePath = existingImagePath;

    try {
      if (portrait != null) {
        final String originalName = portrait.path.split(Platform.pathSeparator).last;
        final String extension = originalName.contains('.')
            ? originalName.split('.').last.toLowerCase()
            : 'jpg';
        final String safeExtension = RegExp(r'^[a-z0-9]{1,8}$').hasMatch(extension)
            ? extension
            : 'jpg';
        uploadedRef = _storage.ref().child(
          'student_reviews/$programId/${ref.id}/portrait.$safeExtension',
        );
        await uploadedRef.putFile(
          portrait,
          SettableMetadata(contentType: _imageMimeType(safeExtension)),
        );
        imageUrl = await uploadedRef.getDownloadURL();
        imagePath = uploadedRef.fullPath;
      }

      await ref.set(<String, dynamic>{
        'programId': programId,
        'programTitle': programTitle,
        'classId': classId,
        'stream': stream,
        'studentName': cleanName,
        'reviewText': cleanReview,
        'studentImageUrl': imageUrl,
        'studentImagePath': imagePath,
        'isActive': isActive,
        'sortOrder': sortOrder,
        'schemaVersion': 1,
        if (reviewId == null) 'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Remove the previous portrait only after the new Firestore data is saved.
      if (portrait != null &&
          existingImagePath.isNotEmpty &&
          existingImagePath != imagePath) {
        try {
          await _storage.ref().child(existingImagePath).delete();
        } catch (_) {
          // The new record is already saved; a failed cleanup must not
          // invalidate the newly stored portrait URL.
        }
      }
      return ref.id;
    } catch (_) {
      // Avoid orphaning a newly uploaded portrait if Firestore write fails.
      if (uploadedRef != null) {
        try {
          await uploadedRef.delete();
        } catch (_) {}
      }
      rethrow;
    }
  }

  String _imageMimeType(String extension) {
    switch (extension) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      case 'heic':
      case 'heif':
        return 'image/heic';
      case 'bmp':
        return 'image/bmp';
      case 'svg':
        return 'image/svg+xml';
      case 'jpg':
      case 'jpeg':
      default:
        return 'image/jpeg';
    }
  }

  Future<void> setReviewActive({
    required String reviewId,
    required bool isActive,
  }) async {
    await _reviews.doc(reviewId).update({
      'isActive': isActive,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateReviewOrder({
    required String reviewId,
    required int sortOrder,
  }) async {
    if (sortOrder < 1 || sortOrder > 3) {
      throw ArgumentError('Review order must be between 1 and 3.');
    }
    await _reviews.doc(reviewId).update({
      'sortOrder': sortOrder,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteReview({
    required String reviewId,
    String imagePath = '',
  }) async {
    if (imagePath.trim().isNotEmpty) {
      try {
        await _storage.ref().child(imagePath).delete();
      } on FirebaseException catch (error) {
        if (error.code != 'object-not-found') rethrow;
      }
    }
    await _reviews.doc(reviewId).delete();
  }
}
