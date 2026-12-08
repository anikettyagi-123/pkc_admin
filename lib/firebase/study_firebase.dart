import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Firebase data layer for PKC academic classes, courses and study material.
///
/// Firestore collections used by this module:
/// - study_programs
/// - study_subjects
/// - study_chapters
/// - study_topics
/// - study_materials
///
/// Every child document stores its parent document IDs. The student app can
/// therefore fetch data by IDs instead of relying on display names.
class StudyMaterialFirebase {
  StudyMaterialFirebase({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> get _programs =>
      _firestore.collection('study_programs');

  CollectionReference<Map<String, dynamic>> get _subjects =>
      _firestore.collection('study_subjects');

  CollectionReference<Map<String, dynamic>> get _chapters =>
      _firestore.collection('study_chapters');

  CollectionReference<Map<String, dynamic>> get _topics =>
      _firestore.collection('study_topics');

  CollectionReference<Map<String, dynamic>> get _materials =>
      _firestore.collection('study_materials');

  // ---------------------------------------------------------------------------
  // PROGRAMS: academic classes and independent courses (JEE, B.Com, CA, etc.)
  // ---------------------------------------------------------------------------

  String _slug(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  /// Creates the standard Class program document when it does not exist.
  /// Classes 11th and 12th have separate Science/Commerce program IDs.
  Future<String> ensureClassProgram({
    required String classId,
    String? stream,
  }) async {
    final String cleanClass = classId.trim();
    final String cleanStream = (stream ?? '').trim();
    final bool senior = cleanClass == '11th' || cleanClass == '12th';

    if (cleanClass.isEmpty) {
      throw ArgumentError('Select a class first.');
    }
    if (senior && cleanStream.isEmpty) {
      throw ArgumentError('Select Science or Commerce for this class.');
    }

    final String programId = senior
        ? 'class_${_slug(cleanClass)}_${_slug(cleanStream)}'
        : 'class_${_slug(cleanClass)}';

    final String title = senior
        ? 'Class $cleanClass • $cleanStream'
        : 'Class $cleanClass';

    final DocumentReference<Map<String, dynamic>> programRef =
    _programs.doc(programId);
    final DocumentSnapshot<Map<String, dynamic>> existingProgram =
    await programRef.get();

    final Map<String, dynamic> programData = <String, dynamic>{
      'programType': 'class',
      'title': title,
      'classId': cleanClass,
      'stream': senior ? cleanStream : null,
      'courseId': null,
      'isActive': true,
      'schemaVersion': 1,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (!existingProgram.exists) {
      programData['createdAt'] = FieldValue.serverTimestamp();
      programData['showOnHome'] = true;
      programData['homeOrder'] = 1;
    } else {
      final Map<String, dynamic> oldData = existingProgram.data() ?? <String, dynamic>{};
      if (!oldData.containsKey('showOnHome')) programData['showOnHome'] = true;
      if (!oldData.containsKey('homeOrder')) programData['homeOrder'] = 1;
    }
    await programRef.set(programData, SetOptions(merge: true));

    return programId;
  }

  /// Creates an independent course such as JEE Main, B.Com or CA Foundation.
  Future<String> createCourse({
    required String title,
    String description = '',
  }) async {
    final String cleanTitle = title.trim();
    if (cleanTitle.isEmpty) throw ArgumentError('Enter a course name.');

    final QuerySnapshot<Map<String, dynamic>> existing = await _programs
        .where('programType', isEqualTo: 'course')
        .get();

    final bool duplicate = existing.docs.any((doc) =>
    (doc.data()['title'] ?? '').toString().trim().toLowerCase() ==
        cleanTitle.toLowerCase());
    if (duplicate) throw StateError('A course with this name already exists.');

    final int nextHomeOrder = existing.docs.fold<int>(0, (maxOrder, doc) {
      final dynamic value = doc.data()['homeOrder'];
      final int order = value is num ? value.toInt() : 0;
      return order > maxOrder ? order : maxOrder;
    }) + 1;

    final DocumentReference<Map<String, dynamic>> ref = _programs.doc();
    await ref.set({
      'programType': 'course',
      'title': cleanTitle,
      'description': description.trim(),
      'classId': null,
      'stream': null,
      'courseId': ref.id,
      'isActive': true,
      'showOnHome': true,
      'homeOrder': nextHomeOrder,
      'schemaVersion': 1,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return ref.id;
  }

  Future<List<Map<String, dynamic>>> getCourses() async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _programs
        .where('programType', isEqualTo: 'course')
        .get();
    final List<Map<String, dynamic>> records = snapshot.docs
        .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
        .where((item) => item['isActive'] != false)
        .toList();
    records.sort((a, b) {
      final int aOrder = a['homeOrder'] is num ? (a['homeOrder'] as num).toInt() : 999999;
      final int bOrder = b['homeOrder'] is num ? (b['homeOrder'] as num).toInt() : 999999;
      final int order = aOrder.compareTo(bOrder);
      if (order != 0) return order;
      return (a['title'] ?? '').toString().toLowerCase().compareTo(
          (b['title'] ?? '').toString().toLowerCase());
    });
    return records;
  }

  // ---------------------------------------------------------------------------
  // SUBJECTS, CHAPTERS AND TOPICS
  // ---------------------------------------------------------------------------

  Future<List<Map<String, dynamic>>> getSubjects(String programId) async {
    final snapshot = await _subjects.where('programId', isEqualTo: programId).get();
    return _sortedRecords(snapshot.docs);
  }

  Future<List<Map<String, dynamic>>> getChapters(String subjectId) async {
    final snapshot = await _chapters.where('subjectId', isEqualTo: subjectId).get();
    return _sortedRecords(snapshot.docs);
  }

  Future<List<Map<String, dynamic>>> getTopics(String chapterId) async {
    final snapshot = await _topics.where('chapterId', isEqualTo: chapterId).get();
    return _sortedRecords(snapshot.docs);
  }

  List<Map<String, dynamic>> _sortedRecords(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
      ) {
    final List<Map<String, dynamic>> records = docs
        .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
        .where((item) => item['isActive'] != false)
        .toList();
    records.sort((a, b) {
      final num aOrder = a['sortOrder'] is num ? a['sortOrder'] as num : 0;
      final num bOrder = b['sortOrder'] is num ? b['sortOrder'] as num : 0;
      final int order = aOrder.compareTo(bOrder);
      if (order != 0) return order;
      return (a['title'] ?? '').toString().toLowerCase().compareTo(
          (b['title'] ?? '').toString().toLowerCase());
    });
    return records;
  }

  Future<String> createSubject({
    required String programId,
    required Map<String, dynamic> program,
    required String title,
    String? catalogSubjectId,
  }) async {
    final QuerySnapshot<Map<String, dynamic>> existing = await _subjects
        .where('programId', isEqualTo: programId)
        .get();

    // Class subjects come from the fixed catalogue. Prevent the same catalogue
    // subject from being added twice to one class/stream.
    if (catalogSubjectId != null && catalogSubjectId.trim().isNotEmpty) {
      final bool alreadyAdded = existing.docs.any((doc) =>
      (doc.data()['catalogSubjectId'] ?? '').toString() ==
          catalogSubjectId.trim());
      if (alreadyAdded) {
        throw StateError('This subject is already added to the selected class.');
      }
    }

    final int nextHomeOrder = existing.docs.fold<int>(0, (maxOrder, doc) {
      final dynamic value = doc.data()['homeOrder'];
      final int order = value is num ? value.toInt() : 0;
      return order > maxOrder ? order : maxOrder;
    }) + 1;
    return _createChild(
      collection: _subjects,
      parentField: 'programId',
      parentId: programId,
      title: title,
      extra: <String, dynamic>{
        ..._programFields(programId, program),
        if (catalogSubjectId != null && catalogSubjectId.trim().isNotEmpty)
          'catalogSubjectId': catalogSubjectId.trim(),
        'showOnHome': true,
        'homeOrder': nextHomeOrder,
      },
    );
  }

  Future<String> createChapter({
    required String programId,
    required Map<String, dynamic> program,
    required String subjectId,
    required String subjectTitle,
    required String title,
  }) async {
    return _createChild(
      collection: _chapters,
      parentField: 'subjectId',
      parentId: subjectId,
      title: title,
      extra: <String, dynamic>{
        ..._programFields(programId, program),
        'subjectId': subjectId,
        'subjectTitle': subjectTitle,
      },
    );
  }

  Future<String> createTopic({
    required String programId,
    required Map<String, dynamic> program,
    required String subjectId,
    required String subjectTitle,
    required String chapterId,
    required String chapterTitle,
    required String title,
  }) async {
    return _createChild(
      collection: _topics,
      parentField: 'chapterId',
      parentId: chapterId,
      title: title,
      extra: <String, dynamic>{
        ..._programFields(programId, program),
        'subjectId': subjectId,
        'subjectTitle': subjectTitle,
        'chapterId': chapterId,
        'chapterTitle': chapterTitle,
      },
    );
  }

  Map<String, dynamic> _programFields(
      String programId,
      Map<String, dynamic> program,
      ) {
    return <String, dynamic>{
      'programId': programId,
      'programType': program['programType'],
      'programTitle': program['title'],
      'classId': program['classId'],
      'stream': program['stream'],
      'courseId': program['courseId'],
    };
  }

  Future<String> _createChild({
    required CollectionReference<Map<String, dynamic>> collection,
    required String parentField,
    required String parentId,
    required String title,
    required Map<String, dynamic> extra,
  }) async {
    final String cleanTitle = title.trim();
    if (cleanTitle.isEmpty) throw ArgumentError('Enter a name first.');

    final QuerySnapshot<Map<String, dynamic>> existing = await collection
        .where(parentField, isEqualTo: parentId)
        .get();
    final bool duplicate = existing.docs.any((doc) =>
    (doc.data()['title'] ?? '').toString().trim().toLowerCase() ==
        cleanTitle.toLowerCase());
    if (duplicate) throw StateError('This name already exists here.');

    final DocumentReference<Map<String, dynamic>> ref = collection.doc();
    await ref.set({
      ...extra,
      'title': cleanTitle,
      'sortOrder': existing.docs.length + 1,
      'isActive': true,
      'schemaVersion': 1,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  // ---------------------------------------------------------------------------
  // MATERIALS
  // ---------------------------------------------------------------------------

  /// Uploads an optional PDF/video file and creates the material record.
  /// For text questions, [questions] contains a question AND its answer.
  Future<String> createMaterial({
    required Map<String, dynamic> program,
    required String programId,
    required String subjectId,
    required String subjectTitle,
    String? chapterId,
    String? chapterTitle,
    String? topicId,
    String? topicTitle,
    required String materialType,
    String materialScope = 'chapter',
    int? paperYear,
    required String contentFormat,
    required String title,
    String description = '',
    String textContent = '',
    List<Map<String, dynamic>> questions = const <Map<String, dynamic>>[],
    int? durationMinutes,
    int? totalMarks,
    String videoUrl = '',
    File? thumbnail,
    File? attachment,
    required bool isPublished,
    bool showOnHome = true,
    int? homeOrder,
  }) async {
    if (homeOrder != null && homeOrder < 1) {
      throw ArgumentError('Home priority must be 1 or greater.');
    }
    final bool subjectWisePyq =
        materialType == 'pyq' && materialScope == 'subject';
    if (subjectWisePyq) {
      if (paperYear == null || paperYear < 1900 ||
          paperYear > DateTime.now().year) {
        throw ArgumentError('A valid four-digit PYQ paper year is required.');
      }
    } else if (chapterId == null || chapterId.trim().isEmpty) {
      throw ArgumentError('Select a chapter before saving chapter-wise material.');
    }
    final String cleanChapterId = (chapterId ?? '').trim();
    final String storageFolder = subjectWisePyq
        ? 'study_materials/$programId/subjects/$subjectId/subject'
        : 'study_materials/$programId/$cleanChapterId/${(topicId == null || topicId.isEmpty) ? 'chapter' : topicId}';
    final DocumentReference<Map<String, dynamic>> materialRef = _materials.doc();
    Reference? storageRef;
    Reference? thumbnailStorageRef;
    String thumbnailUrl = '';
    String thumbnailPath = '';
    String fileUrl = '';
    String filePath = '';
    String fileName = '';

    try {
      if (thumbnail != null) {
        thumbnailStorageRef = _storage
            .ref()
            .child('$storageFolder/${materialRef.id}/thumbnail.jpg');
        await thumbnailStorageRef.putFile(
          thumbnail,
          SettableMetadata(contentType: 'image/jpeg'),
        );
        thumbnailUrl = await thumbnailStorageRef.getDownloadURL();
        thumbnailPath = thumbnailStorageRef.fullPath;
      }

      if (attachment != null) {
        fileName = attachment.path.split(Platform.pathSeparator).last;
        final String safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
        final String extension = safeName.contains('.')
            ? safeName.split('.').last.toLowerCase()
            : (contentFormat == 'pdf' ? 'pdf' : 'mp4');
        storageRef = _storage
            .ref()
            .child('$storageFolder/${materialRef.id}/content.$extension');

        await storageRef.putFile(
          attachment,
          SettableMetadata(contentType: _mimeType(contentFormat, extension)),
        );
        fileUrl = await storageRef.getDownloadURL();
        filePath = storageRef.fullPath;
      }

      final Map<String, dynamic> programData = _programFields(programId, program);
      int resolvedHomeOrder = homeOrder ?? 1;
      if (homeOrder == null) {
        final QuerySnapshot<Map<String, dynamic>> existingHomeItems = await _materials
            .where('subjectId', isEqualTo: subjectId)
            .get();
        int maxOrder = 0;
        for (final doc in existingHomeItems.docs) {
          final data = doc.data();
          if ((data['materialType'] ?? '').toString() != materialType) continue;
          final dynamic orderValue = data['homeOrder'];
          final int order = orderValue is num ? orderValue.toInt() : 0;
          if (order > maxOrder) maxOrder = order;
        }
        resolvedHomeOrder = maxOrder + 1;
      }
      await materialRef.set({
        ...programData,
        'subjectId': subjectId,
        'subjectTitle': subjectTitle,
        'chapterId': subjectWisePyq ? null : cleanChapterId,
        'chapterTitle': subjectWisePyq ? null : chapterTitle,
        'topicId': subjectWisePyq || topicId == null || topicId.isEmpty
            ? null
            : topicId,
        'topicTitle': subjectWisePyq
            ? 'Subject-level PYQ paper'
            : (topicTitle == null || topicTitle.isEmpty)
            ? 'Chapter-level material'
            : topicTitle,
        'materialScope': subjectWisePyq ? 'subject' : 'chapter',
        if (subjectWisePyq) 'paperYear': paperYear,
        'materialType': materialType,
        'contentFormat': contentFormat,
        'title': title.trim(),
        'description': description.trim(),
        'content': textContent.trim(),
        'questions': questions,
        if (durationMinutes != null) 'durationMinutes': durationMinutes,
        if (totalMarks != null) 'totalMarks': totalMarks,
        'videoUrl': videoUrl.trim(),
        'thumbnailUrl': thumbnailUrl,
        'thumbnailPath': thumbnailPath,
        'thumbnailName': thumbnail != null ? 'thumbnail.jpg' : '',
        'fileUrl': fileUrl,
        'filePath': filePath,
        'fileName': fileName,
        'isPublished': isPublished,
        'showOnHome': showOnHome,
        'homeOrder': resolvedHomeOrder,
        'sortOrder': 0,
        'schemaVersion': 1,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return materialRef.id;
    } catch (_) {
      // Do not leave an orphaned upload if the Firestore write fails.
      if (storageRef != null) {
        try {
          await storageRef.delete();
        } catch (_) {
          // Preserve the original upload/database error.
        }
      }
      if (thumbnailStorageRef != null) {
        try {
          await thumbnailStorageRef.delete();
        } catch (_) {
          // Preserve the original upload/database error.
        }
      }
      rethrow;
    }
  }

  String _mimeType(String format, String extension) {
    if (format == 'pdf') return 'application/pdf';
    switch (extension) {
      case 'mov':
        return 'video/quicktime';
      case 'webm':
        return 'video/webm';
      case 'm4v':
        return 'video/x-m4v';
      default:
        return 'video/mp4';
    }
  }

  Future<List<Map<String, dynamic>>> getMaterials({
    String? chapterId,
    String? subjectId,
    String? topicId,
  }) async {
    QuerySnapshot<Map<String, dynamic>> snapshot;

    if (chapterId != null && chapterId.trim().isNotEmpty) {
      // Keep the existing chapter-wise query and topic filtering unchanged.
      snapshot = await _materials
          .where('chapterId', isEqualTo: chapterId)
          .get();
    } else if (subjectId != null && subjectId.trim().isNotEmpty) {
      // Subject-level PYQs are queried by subject and filtered locally, so no
      // composite Firestore index is required.
      snapshot = await _materials
          .where('subjectId', isEqualTo: subjectId)
          .get();
    } else {
      return <Map<String, dynamic>>[];
    }

    final List<Map<String, dynamic>> records = snapshot.docs
        .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
        .where((item) {
      if (chapterId == null || chapterId.trim().isEmpty) {
        return item['materialType'] == 'pyq' &&
            item['materialScope'] == 'subject';
      }

      final String savedTopicId = (item['topicId'] ?? '').toString();
      // Chapter-level material remains visible while a topic is selected.
      if (topicId != null && topicId.isNotEmpty) {
        return savedTopicId.isEmpty || savedTopicId == topicId;
      }
      return savedTopicId.isEmpty;
    }).toList();

    records.sort((a, b) {
      final dynamic aDate = a['createdAt'];
      final dynamic bDate = b['createdAt'];
      if (aDate is Timestamp && bDate is Timestamp) {
        return bDate.compareTo(aDate);
      }
      return (a['title'] ?? '')
          .toString()
          .compareTo((b['title'] ?? '').toString());
    });
    return records;
  }

  // ---------------------------------------------------------------------------
  // EDIT EXISTING PROGRAM / SUBJECT / CHAPTER / TOPIC / MATERIAL RECORDS
  // ---------------------------------------------------------------------------

  Future<void> updateCourse({
    required String programId,
    required String title,
    required String description,
    required bool showOnHome,
    required int homeOrder,
  }) async {
    final String cleanTitle = title.trim();
    if (cleanTitle.isEmpty) throw ArgumentError('Course name cannot be empty.');
    if (homeOrder < 1) throw ArgumentError('Home priority must be 1 or greater.');
    final existing = await _programs.where('programType', isEqualTo: 'course').get();
    final duplicate = existing.docs.any((doc) => doc.id != programId &&
        (doc.data()['title'] ?? '').toString().trim().toLowerCase() == cleanTitle.toLowerCase());
    if (duplicate) throw StateError('A course with this name already exists.');

    await _programs.doc(programId).update({
      'title': cleanTitle,
      'description': description.trim(),
      'showOnHome': showOnHome,
      'homeOrder': homeOrder,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    for (final collection in <CollectionReference<Map<String, dynamic>>>[
      _subjects, _chapters, _topics, _materials,
    ]) {
      final docs = await collection.where('programId', isEqualTo: programId).get();
      await _updateQueryDocs(docs, <String, dynamic>{'programTitle': cleanTitle});
    }
  }

  Future<void> updateSubject({
    required String subjectId,
    required String programId,
    required String title,
    required int sortOrder,
    required bool showOnHome,
    required int homeOrder,
  }) async {
    final String cleanTitle = title.trim();
    if (cleanTitle.isEmpty) throw ArgumentError('Subject name cannot be empty.');
    if (sortOrder < 1 || homeOrder < 1) throw ArgumentError('Priority must be 1 or greater.');
    final existing = await _subjects.where('programId', isEqualTo: programId).get();
    final duplicate = existing.docs.any((doc) => doc.id != subjectId &&
        (doc.data()['title'] ?? '').toString().trim().toLowerCase() == cleanTitle.toLowerCase());
    if (duplicate) throw StateError('This subject already exists in the selected program.');

    await _subjects.doc(subjectId).update({
      'title': cleanTitle,
      'sortOrder': sortOrder,
      'showOnHome': showOnHome,
      'homeOrder': homeOrder,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    for (final collection in <CollectionReference<Map<String, dynamic>>>[
      _chapters, _topics, _materials,
    ]) {
      final docs = await collection.where('subjectId', isEqualTo: subjectId).get();
      await _updateQueryDocs(docs, <String, dynamic>{'subjectTitle': cleanTitle});
    }
  }

  Future<void> updateChapter({
    required String chapterId,
    required String subjectId,
    required String title,
    required int sortOrder,
  }) async {
    final String cleanTitle = title.trim();
    if (cleanTitle.isEmpty) throw ArgumentError('Chapter name cannot be empty.');
    if (sortOrder < 1) throw ArgumentError('Chapter order must be 1 or greater.');
    final existing = await _chapters.where('subjectId', isEqualTo: subjectId).get();
    final duplicate = existing.docs.any((doc) => doc.id != chapterId &&
        (doc.data()['title'] ?? '').toString().trim().toLowerCase() == cleanTitle.toLowerCase());
    if (duplicate) throw StateError('This chapter already exists in the selected subject.');

    await _chapters.doc(chapterId).update({
      'title': cleanTitle,
      'sortOrder': sortOrder,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    for (final collection in <CollectionReference<Map<String, dynamic>>>[
      _topics, _materials,
    ]) {
      final docs = await collection.where('chapterId', isEqualTo: chapterId).get();
      await _updateQueryDocs(docs, <String, dynamic>{'chapterTitle': cleanTitle});
    }
  }

  Future<void> updateTopic({
    required String topicId,
    required String chapterId,
    required String title,
    required int sortOrder,
  }) async {
    final String cleanTitle = title.trim();
    if (cleanTitle.isEmpty) throw ArgumentError('Topic name cannot be empty.');
    if (sortOrder < 1) throw ArgumentError('Topic order must be 1 or greater.');
    final existing = await _topics.where('chapterId', isEqualTo: chapterId).get();
    final duplicate = existing.docs.any((doc) => doc.id != topicId &&
        (doc.data()['title'] ?? '').toString().trim().toLowerCase() == cleanTitle.toLowerCase());
    if (duplicate) throw StateError('This topic already exists in the selected chapter.');

    await _topics.doc(topicId).update({
      'title': cleanTitle,
      'sortOrder': sortOrder,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    final materials = await _materials.where('topicId', isEqualTo: topicId).get();
    await _updateQueryDocs(materials, <String, dynamic>{'topicTitle': cleanTitle});
  }

  Future<void> updateMaterialDetails({
    required String materialId,
    required String title,
    required String description,
    required bool showOnHome,
    required int homeOrder,
    String? videoUrl,
  }) async {
    final String cleanTitle = title.trim();
    if (cleanTitle.isEmpty) throw ArgumentError('Material title cannot be empty.');
    if (homeOrder < 1) throw ArgumentError('Home priority must be 1 or greater.');
    final Map<String, dynamic> updates = <String, dynamic>{
      'title': cleanTitle,
      'description': description.trim(),
      'showOnHome': showOnHome,
      'homeOrder': homeOrder,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (videoUrl != null) updates['videoUrl'] = videoUrl.trim();
    await _materials.doc(materialId).update(updates);
  }

  /// Firestore batches are limited to 500 writes. Use smaller chunks so a
  /// parent rename can safely update denormalised titles across many children.
  Future<void> _updateQueryDocs(
      QuerySnapshot<Map<String, dynamic>> snapshot,
      Map<String, dynamic> updates,
      ) async {
    const int chunkSize = 450;
    for (var start = 0; start < snapshot.docs.length; start += chunkSize) {
      final batch = _firestore.batch();
      final end = (start + chunkSize < snapshot.docs.length)
          ? start + chunkSize
          : snapshot.docs.length;
      for (final doc in snapshot.docs.sublist(start, end)) {
        batch.update(doc.reference, updates);
      }
      await batch.commit();
    }
  }

  Future<void> updateMaterialPublished({
    required String materialId,
    required bool isPublished,
  }) async {
    await _materials.doc(materialId).update({
      'isPublished': isPublished,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteMaterial({
    required String materialId,
    String filePath = '',
    String thumbnailPath = '',
  }) async {
    if (filePath.trim().isNotEmpty) {
      try {
        await _storage.ref().child(filePath).delete();
      } on FirebaseException catch (error) {
        if (error.code != 'object-not-found') rethrow;
      }
    }
    if (thumbnailPath.trim().isNotEmpty) {
      try {
        await _storage.ref().child(thumbnailPath).delete();
      } on FirebaseException catch (error) {
        if (error.code != 'object-not-found') rethrow;
      }
    }
    await _materials.doc(materialId).delete();
  }
}

