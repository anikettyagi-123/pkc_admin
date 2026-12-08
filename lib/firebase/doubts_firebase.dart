import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class DoubtsFirebase {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _doubts =>
      _firestore.collection('student_doubts');

  /// Streams all student doubts, newest first.
  Stream<QuerySnapshot<Map<String, dynamic>>> watchAllDoubts() {
    return _doubts.orderBy('createdAt', descending: true).snapshots();
  }

  /// Uploads an optional teacher answer image and returns its download URL.
  Future<Map<String, String>> uploadReplyImage({
    required String doubtId,
    required File image,
  }) async {
    final extension = image.path.contains('.')
        ? image.path.split('.').last.toLowerCase()
        : 'jpg';

    final safeExtension = RegExp(r'^[a-z0-9]+$').hasMatch(extension)
        ? extension
        : 'jpg';

    final path =
        'student_doubt_replies/$doubtId/reply_${DateTime.now().millisecondsSinceEpoch}.$safeExtension';

    final ref = _storage.ref().child(path);
    await ref.putFile(image);
    final url = await ref.getDownloadURL();

    return {'url': url, 'path': path};
  }

  /// Saves the teacher's answer on the original doubt document.
  Future<void> saveReply({
    required String doubtId,
    required String replyText,
    String? replyImageUrl,
    String? replyImagePath,
  }) async {
    await _doubts.doc(doubtId).update({
      'adminResponseText': replyText.trim(),
      'adminResponseImageUrl': replyImageUrl,
      'adminResponseImagePath': replyImagePath,
      'status': 'solved',
      'updatedAt': FieldValue.serverTimestamp(),
      'resolvedAt': FieldValue.serverTimestamp(),
    });
  }
}
