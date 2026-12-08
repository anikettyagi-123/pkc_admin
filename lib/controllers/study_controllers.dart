import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../firebase/study_firebase.dart';



/// One text question and answer pair used by Important Questions and PYQ.
class StudyQuestionDraft {
  StudyQuestionDraft()
      : question = TextEditingController(),
        answer = TextEditingController(),
        year = TextEditingController();

  final TextEditingController question;
  final TextEditingController answer;
  final TextEditingController year;

  Map<String, dynamic> toMap({required bool includeYear}) => {
    'question': question.text.trim(),
    'answer': answer.text.trim(),
    if (includeYear && year.text.trim().isNotEmpty)
      'year': year.text.trim(),
  };

  void dispose() {
    question.dispose();
    answer.dispose();
    year.dispose();
  }
}

/// One multiple-choice question with exactly four options.
class StudyMcqDraft {
  StudyMcqDraft()
      : question = TextEditingController(),
        options = List<TextEditingController>.generate(
          4,
              (_) => TextEditingController(),
        );

  final TextEditingController question;
  final List<TextEditingController> options;
  final RxInt correctOptionIndex = 0.obs;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'question': question.text.trim(),
    'options': options.map((option) => option.text.trim()).toList(),
    'correctAnswer': options[correctOptionIndex.value].text.trim(),
    'correctOptionIndex': correctOptionIndex.value,
  };

  void dispose() {
    question.dispose();
    for (final TextEditingController option in options) {
      option.dispose();
    }
  }
}


/// A written test-series question. It intentionally has no options or answer.
class TestSeriesQuestionDraft {
  TestSeriesQuestionDraft()
      : question = TextEditingController(),
        marks = TextEditingController();

  final TextEditingController question;
  final TextEditingController marks;
  final RxString importance = 'Normal'.obs;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'question': question.text.trim(),
    'marks': int.parse(marks.text.trim()),
    'importance': importance.value,
    'questionType': 'written',
  };

  void dispose() {
    question.dispose();
    marks.dispose();
  }
}

/// GetX controller for the PKC Study Material admin flow.
///
/// Flow: Class/Course -> Subject -> Chapter -> optional Topic -> Material.
/// It stores the IDs returned by Firestore and reuses those IDs in every child.
class StudyMaterialController extends GetxController {
  StudyMaterialController({StudyMaterialFirebase? service})
      : _firebase = service ?? StudyMaterialFirebase();

  final StudyMaterialFirebase _firebase;

  // ---------------------------------------------------------------------------
  // PROGRAM SELECTION
  // ---------------------------------------------------------------------------

  static const List<String> classOptions = <String>[
    '8th',
    '9th',
    '10th',
    '11th',
    '12th',
  ];
  static const List<String> streamOptions = <String>['Science', 'Commerce'];

  /// Fixed catalogue used only for academic classes. Independent courses keep
  /// their existing manually-created subject flow.
  static const Map<String, List<Map<String, String>>> classSubjectCatalogue = {
    '8th': [
      {'id': 'mathematics', 'title': 'Mathematics'},
      {'id': 'science', 'title': 'Science'},
      {'id': 'social_science', 'title': 'Social Studies'},
      {'id': 'english', 'title': 'English'},
      {'id': 'hindi', 'title': 'Hindi'},
      {'id': 'sanskrit', 'title': 'Sanskrit'},
      {'id': 'computer_applications', 'title': 'Computer Applications'},
      {'id': 'general_knowledge', 'title': 'General Knowledge'},
    ],
    '9th': [
      {'id': 'mathematics', 'title': 'Mathematics'},
      {'id': 'science', 'title': 'Science'},
      {'id': 'social_science', 'title': 'Social Studies'},
      {'id': 'english', 'title': 'English'},
      {'id': 'hindi', 'title': 'Hindi'},
      {'id': 'sanskrit', 'title': 'Sanskrit'},
      {'id': 'information_technology', 'title': 'Information Technology'},
      {'id': 'art_education', 'title': 'Art Education'},
      {'id': 'physical_education', 'title': 'Physical Education'},
    ],
    '10th': [
      {'id': 'mathematics', 'title': 'Mathematics'},
      {'id': 'science', 'title': 'Science'},
      {'id': 'social_science', 'title': 'Social Studies'},
      {'id': 'english', 'title': 'English'},
      {'id': 'hindi', 'title': 'Hindi'},
      {'id': 'sanskrit', 'title': 'Sanskrit'},
      {'id': 'information_technology', 'title': 'Information Technology'},
      {'id': 'art_education', 'title': 'Art Education'},
      {'id': 'physical_education', 'title': 'Physical Education'},
    ],
    '11th_science': [
      {'id': 'physics', 'title': 'Physics'},
      {'id': 'chemistry', 'title': 'Chemistry'},
      {'id': 'mathematics', 'title': 'Mathematics'},
      {'id': 'biology', 'title': 'Biology'},
      {'id': 'english', 'title': 'English'},
      {'id': 'hindi', 'title': 'Hindi'},
      {'id': 'computer_science', 'title': 'Computer Science'},
      {'id': 'informatics_practices', 'title': 'Informatics Practices'},
      {'id': 'physical_education', 'title': 'Physical Education'},
      {'id': 'engineering_graphics', 'title': 'Engineering Graphics'},
    ],
    '12th_science': [
      {'id': 'physics', 'title': 'Physics'},
      {'id': 'chemistry', 'title': 'Chemistry'},
      {'id': 'mathematics', 'title': 'Mathematics'},
      {'id': 'biology', 'title': 'Biology'},
      {'id': 'english', 'title': 'English'},
      {'id': 'hindi', 'title': 'Hindi'},
      {'id': 'computer_science', 'title': 'Computer Science'},
      {'id': 'informatics_practices', 'title': 'Informatics Practices'},
      {'id': 'physical_education', 'title': 'Physical Education'},
      {'id': 'engineering_graphics', 'title': 'Engineering Graphics'},
    ],
    '11th_commerce': [
      {'id': 'accountancy', 'title': 'Accountancy'},
      {'id': 'business_studies', 'title': 'Business Studies'},
      {'id': 'economics', 'title': 'Economics'},
      {'id': 'english', 'title': 'English'},
      {'id': 'mathematics', 'title': 'Mathematics'},
      {'id': 'applied_mathematics', 'title': 'Applied Mathematics'},
      {'id': 'informatics_practices', 'title': 'Informatics Practices'},
      {'id': 'entrepreneurship', 'title': 'Entrepreneurship'},
      {'id': 'physical_education', 'title': 'Physical Education'},
    ],
    '12th_commerce': [
      {'id': 'accountancy', 'title': 'Accountancy'},
      {'id': 'business_studies', 'title': 'Business Studies'},
      {'id': 'economics', 'title': 'Economics'},
      {'id': 'english', 'title': 'English'},
      {'id': 'mathematics', 'title': 'Mathematics'},
      {'id': 'applied_mathematics', 'title': 'Applied Mathematics'},
      {'id': 'informatics_practices', 'title': 'Informatics Practices'},
      {'id': 'entrepreneurship', 'title': 'Entrepreneurship'},
      {'id': 'physical_education', 'title': 'Physical Education'},
    ],
  };

  final RxnString selectedClassCatalogSubjectId = RxnString();

  List<Map<String, String>> get availableClassSubjects {
    final String classId = selectedClass.value ?? '';
    final String key = needsStream
        ? '${classId}_${(selectedStream.value ?? '').toLowerCase()}'
        : classId;
    return classSubjectCatalogue[key] ?? const <Map<String, String>>[];
  }

  final RxString programType = 'class'.obs; // class | course
  final RxnString selectedClass = RxnString();
  final RxnString selectedStream = RxnString();
  final RxnString selectedProgramId = RxnString();
  final RxnString selectedProgramTitle = RxnString();
  final RxList<Map<String, dynamic>> courses = <Map<String, dynamic>>[].obs;
  final RxBool isLoadingCourses = false.obs;
  final RxBool isLoadingProgram = false.obs;

  final TextEditingController courseNameController = TextEditingController();
  final TextEditingController courseDescriptionController =
  TextEditingController();

  // ---------------------------------------------------------------------------
  // STRUCTURE: SUBJECT -> CHAPTER -> TOPIC
  // ---------------------------------------------------------------------------

  final RxList<Map<String, dynamic>> subjects = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> chapters = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> topics = <Map<String, dynamic>>[].obs;
  final RxnString selectedSubjectId = RxnString();
  final RxnString selectedSubjectTitle = RxnString();
  final RxnString selectedChapterId = RxnString();
  final RxnString selectedChapterTitle = RxnString();
  final RxnString selectedTopicId = RxnString();
  final RxnString selectedTopicTitle = RxnString();

  final TextEditingController subjectNameController = TextEditingController();
  final TextEditingController chapterNameController = TextEditingController();
  final TextEditingController topicNameController = TextEditingController();

  final RxBool isLoadingSubjects = false.obs;
  final RxBool isLoadingChapters = false.obs;
  final RxBool isLoadingTopics = false.obs;

  // ---------------------------------------------------------------------------
  // MATERIAL FORM
  // ---------------------------------------------------------------------------

  static const Map<String, String> materialTypes = <String, String>{
    'notes': 'Notes',
    'summary': 'Summary',
    'important_questions': 'Important Questions',
    'videos': 'Videos',
    'pyq': 'Previous Year Questions',
    'mcq': 'MCQ',
    'test_series': 'Test Series',
  };

  final RxString materialType = 'notes'.obs;
  // Chapter-wise remains the default so the existing upload flow is unchanged.
  // Subject-wise is enabled only by the dedicated PYQ action in the view.
  final RxString pyqUploadScope = 'chapter'.obs; // chapter | subject
  // For non-video material: text | pdf. For videos: video_url | video_file.
  final RxString contentFormat = 'text'.obs;
  final RxBool isPublished = true.obs;
  // Home placement is separate from publishing: drafts remain hidden from
  // students even when showOnHome is enabled.
  final RxBool showOnHome = true.obs;
  final TextEditingController homeOrderController = TextEditingController();

  final TextEditingController materialTitleController = TextEditingController();
  final TextEditingController materialDescriptionController =
  TextEditingController();
  final TextEditingController textContentController = TextEditingController();
  final TextEditingController videoUrlController = TextEditingController();
  final TextEditingController testDurationController = TextEditingController();
  final TextEditingController testTotalMarksController = TextEditingController();
  // Subject-wise PYQ papers have one paper-level year, stored as an integer.
  final TextEditingController paperYearController = TextEditingController();

  final Rxn<File> selectedAttachment = Rxn<File>();
  final Rxn<File> selectedVideoThumbnail = Rxn<File>();
  final RxString selectedVideoThumbnailName = ''.obs;
  final RxBool isPickingVideoThumbnail = false.obs;
  final RxString selectedAttachmentName = ''.obs;
  final RxBool isPickingAttachment = false.obs;
  final RxBool isSavingMaterial = false.obs;
  final Rxn<Map<String, dynamic>> lastSavedMaterial =
  Rxn<Map<String, dynamic>>();

  final RxList<StudyQuestionDraft> questionDrafts = <StudyQuestionDraft>[
    StudyQuestionDraft(),
  ].obs;
  final RxList<StudyMcqDraft> mcqDrafts = <StudyMcqDraft>[
    StudyMcqDraft(),
  ].obs;
  final RxList<TestSeriesQuestionDraft> testSeriesQuestionDrafts =
      <TestSeriesQuestionDraft>[TestSeriesQuestionDraft()].obs;

  // ---------------------------------------------------------------------------
  // EXISTING MATERIALS
  // ---------------------------------------------------------------------------

  final RxList<Map<String, dynamic>> uploadedMaterials =
      <Map<String, dynamic>>[].obs;
  final RxBool isLoadingMaterials = false.obs;

  bool get needsStream =>
      selectedClass.value == '11th' || selectedClass.value == '12th';

  bool get isQuestionType =>
      materialType.value == 'important_questions' || materialType.value == 'pyq';

  bool get isMcqType => materialType.value == 'mcq';

  bool get isTestSeriesType => materialType.value == 'test_series';

  bool get isVideoType => materialType.value == 'videos';

  bool get isSubjectWisePyq =>
      materialType.value == 'pyq' && pyqUploadScope.value == 'subject';

  @override
  void onInit() {
    super.onInit();
    loadCourses();
  }

  // ---------------------------------------------------------------------------
  // CLASS / COURSE
  // ---------------------------------------------------------------------------

  Future<void> setProgramType(String value) async {
    if (programType.value == value) return;
    programType.value = value;
    _clearHierarchy();
    selectedProgramId.value = null;
    selectedProgramTitle.value = null;
    selectedClass.value = null;
    selectedStream.value = null;
    selectedClassCatalogSubjectId.value = null;
    if (value == 'course') await loadCourses();
  }

  Future<void> loadCourses() async {
    try {
      isLoadingCourses.value = true;
      courses.assignAll(await _firebase.getCourses());
    } catch (error) {
      _showError('Could not load courses', error);
    } finally {
      isLoadingCourses.value = false;
    }
  }

  Future<void> selectClassProgram() async {
    final String? classId = selectedClass.value;
    if (classId == null || classId.isEmpty) {
      _message('Select class', 'Choose a class before continuing.');
      return;
    }
    if (needsStream && (selectedStream.value ?? '').isEmpty) {
      _message('Select stream', 'Choose Science or Commerce.');
      return;
    }

    try {
      isLoadingProgram.value = true;
      final String id = await _firebase.ensureClassProgram(
        classId: classId,
        stream: needsStream ? selectedStream.value : null,
      );
      selectedProgramId.value = id;
      selectedClassCatalogSubjectId.value = null;
      selectedProgramTitle.value = needsStream
          ? 'Class $classId • ${selectedStream.value}'
          : 'Class $classId';
      await _loadSubjects();
      _message('Class ready', 'Now add or select a subject.');
    } catch (error) {
      _showError('Could not open class', error);
    } finally {
      isLoadingProgram.value = false;
    }
  }

  Future<void> selectCourse(String? courseId) async {
    if (courseId == null || courseId.isEmpty) return;
    final Map<String, dynamic> course = courses.firstWhere(
          (item) => item['id'] == courseId,
      orElse: () => <String, dynamic>{},
    );
    if (course.isEmpty) return;

    selectedProgramId.value = courseId;
    selectedProgramTitle.value = (course['title'] ?? '').toString();
    _clearHierarchy(keepProgram: true);
    await _loadSubjects();
  }

  Future<void> createCourse() async {
    final String title = courseNameController.text.trim();
    if (title.isEmpty) {
      _message('Course name required', 'Enter a name such as JEE Main, B.Com or CA.');
      return;
    }

    try {
      isLoadingProgram.value = true;
      final String id = await _firebase.createCourse(
        title: title,
        description: courseDescriptionController.text,
      );
      courseNameController.clear();
      courseDescriptionController.clear();
      await loadCourses();
      await selectCourse(id);
      _message('Course created', 'You can now add its subjects and chapters.');
    } catch (error) {
      _showError('Could not create course', error);
    } finally {
      isLoadingProgram.value = false;
    }
  }

  // ---------------------------------------------------------------------------
  // SUBJECTS, CHAPTERS AND TOPICS
  // ---------------------------------------------------------------------------

  Future<void> _loadSubjects() async {
    final String? programId = selectedProgramId.value;
    if (programId == null) return;
    try {
      isLoadingSubjects.value = true;
      subjects.assignAll(await _firebase.getSubjects(programId));
    } catch (error) {
      _showError('Could not load subjects', error);
    } finally {
      isLoadingSubjects.value = false;
    }
  }

  Future<void> addSelectedClassSubject() async {
    final String? programId = selectedProgramId.value;
    final String? catalogSubjectId = selectedClassCatalogSubjectId.value;

    if (programType.value != 'class') return;
    if (programId == null || programId.isEmpty) {
      _message('Select a class', 'Load the class and stream first.');
      return;
    }
    if (catalogSubjectId == null || catalogSubjectId.isEmpty) {
      _message('Select a subject', 'Choose a subject from the list.');
      return;
    }

    final Map<String, String> selected = availableClassSubjects.firstWhere(
          (item) => item['id'] == catalogSubjectId,
      orElse: () => <String, String>{},
    );
    if (selected.isEmpty) {
      _message('Subject unavailable', 'Choose a subject for the selected class and stream.');
      return;
    }

    final String title = selected['title']!;
    try {
      final String id = await _firebase.createSubject(
        programId: programId,
        program: _currentProgramMap(),
        title: title,
        catalogSubjectId: catalogSubjectId,
      );
      selectedClassCatalogSubjectId.value = null;
      await _loadSubjects();
      await selectSubject(id);
      _message('Subject added', '$title is now part of this class.');
    } catch (error) {
      _showError('Could not add subject', error);
    }
  }

  /// Manual subject creation remains unchanged for independent courses.
  Future<void> addSubject() async {
    final String? programId = selectedProgramId.value;
    final String title = subjectNameController.text.trim();
    if (programId == null) {
      _message('Select a class or course', 'Choose the learning program first.');
      return;
    }
    if (title.isEmpty) {
      _message('Subject name required', 'Enter the subject name.');
      return;
    }

    try {
      final String id = await _firebase.createSubject(
        programId: programId,
        program: _currentProgramMap(),
        title: title,
      );
      subjectNameController.clear();
      await _loadSubjects();
      await selectSubject(id);
      _message('Subject added', '$title is now part of this program.');
    } catch (error) {
      _showError('Could not add subject', error);
    }
  }

  Future<void> selectSubject(String? subjectId) async {
    if (subjectId == null || subjectId.isEmpty) return;
    final Map<String, dynamic> subject = subjects.firstWhere(
          (item) => item['id'] == subjectId,
      orElse: () => <String, dynamic>{},
    );
    if (subject.isEmpty) return;

    selectedSubjectId.value = subjectId;
    selectedSubjectTitle.value = (subject['title'] ?? '').toString();
    selectedChapterId.value = null;
    selectedChapterTitle.value = null;
    pyqUploadScope.value = 'chapter';
    selectedTopicId.value = null;
    selectedTopicTitle.value = null;
    chapters.clear();
    topics.clear();
    uploadedMaterials.clear();
    await _loadChapters();
  }

  Future<void> _loadChapters() async {
    final String? subjectId = selectedSubjectId.value;
    if (subjectId == null) return;
    try {
      isLoadingChapters.value = true;
      chapters.assignAll(await _firebase.getChapters(subjectId));
    } catch (error) {
      _showError('Could not load chapters', error);
    } finally {
      isLoadingChapters.value = false;
    }
  }

  Future<void> addChapter() async {
    final String? programId = selectedProgramId.value;
    final String? subjectId = selectedSubjectId.value;
    final String title = chapterNameController.text.trim();
    if (programId == null || subjectId == null) {
      _message('Select a subject', 'Choose a program and subject first.');
      return;
    }
    if (title.isEmpty) {
      _message('Chapter name required', 'Enter the chapter name.');
      return;
    }

    try {
      final String id = await _firebase.createChapter(
        programId: programId,
        program: _currentProgramMap(),
        subjectId: subjectId,
        subjectTitle: selectedSubjectTitle.value ?? '',
        title: title,
      );
      chapterNameController.clear();
      await _loadChapters();
      await selectChapter(id);
      _message('Chapter added', '$title is now available under ${selectedSubjectTitle.value}.');
    } catch (error) {
      _showError('Could not add chapter', error);
    }
  }

  Future<void> selectChapter(String? chapterId) async {
    if (chapterId == null || chapterId.isEmpty) return;
    final bool leavingSubjectWisePyq = isSubjectWisePyq;
    final Map<String, dynamic> chapter = chapters.firstWhere(
          (item) => item['id'] == chapterId,
      orElse: () => <String, dynamic>{},
    );
    if (chapter.isEmpty) return;

    selectedChapterId.value = chapterId;
    selectedChapterTitle.value = (chapter['title'] ?? '').toString();
    pyqUploadScope.value = 'chapter';
    if (leavingSubjectWisePyq) contentFormat.value = 'text';
    selectedTopicId.value = null;
    selectedTopicTitle.value = null;
    topics.clear();
    await _loadTopics();
    await loadMaterials();
  }

  /// Opens the subject-level PYQ uploader without requiring a chapter.
  /// Existing chapter selection is cleared only for this upload session;
  /// the chapter documents themselves are not changed.
  Future<void> startSubjectWisePyq() async {
    if (selectedProgramId.value == null || selectedSubjectId.value == null) {
      _message('Select a subject', 'Choose a class/course and subject first.');
      return;
    }

    selectedChapterId.value = null;
    selectedChapterTitle.value = null;
    selectedTopicId.value = null;
    selectedTopicTitle.value = null;
    topics.clear();
    uploadedMaterials.clear();
    pyqUploadScope.value = 'subject';
    changeMaterialType('pyq');
    pyqUploadScope.value = 'subject';
    contentFormat.value = 'pdf';
    paperYearController.clear();
    videoUrlController.clear();
    materialTitleController.clear();
    materialDescriptionController.clear();
    textContentController.clear();
    videoUrlController.clear();
    testDurationController.clear();
    testTotalMarksController.clear();
    homeOrderController.clear();
    showOnHome.value = true;
    _resetQuestionDrafts();
    await loadMaterials();
  }

  Future<void> _loadTopics() async {
    final String? chapterId = selectedChapterId.value;
    if (chapterId == null) return;
    try {
      isLoadingTopics.value = true;
      topics.assignAll(await _firebase.getTopics(chapterId));
    } catch (error) {
      _showError('Could not load topics', error);
    } finally {
      isLoadingTopics.value = false;
    }
  }

  Future<void> addTopic() async {
    final String? programId = selectedProgramId.value;
    final String? subjectId = selectedSubjectId.value;
    final String? chapterId = selectedChapterId.value;
    final String title = topicNameController.text.trim();
    if (programId == null || subjectId == null || chapterId == null) {
      _message('Select a chapter', 'Choose the program, subject and chapter first.');
      return;
    }
    if (title.isEmpty) {
      _message('Topic name required', 'Enter the topic name.');
      return;
    }

    try {
      final String id = await _firebase.createTopic(
        programId: programId,
        program: _currentProgramMap(),
        subjectId: subjectId,
        subjectTitle: selectedSubjectTitle.value ?? '',
        chapterId: chapterId,
        chapterTitle: selectedChapterTitle.value ?? '',
        title: title,
      );
      topicNameController.clear();
      await _loadTopics();
      await selectTopic(id);
      _message('Topic added', '$title is ready for study material.');
    } catch (error) {
      _showError('Could not add topic', error);
    }
  }

  Future<void> selectTopic(String? topicId) async {
    if (topicId == null || topicId.isEmpty) {
      selectedTopicId.value = null;
      selectedTopicTitle.value = null;
      await loadMaterials();
      return;
    }
    final Map<String, dynamic> topic = topics.firstWhere(
          (item) => item['id'] == topicId,
      orElse: () => <String, dynamic>{},
    );
    if (topic.isEmpty) return;
    selectedTopicId.value = topicId;
    selectedTopicTitle.value = (topic['title'] ?? '').toString();
    await loadMaterials();
  }

  Map<String, dynamic> _currentProgramMap() {
    final String? id = selectedProgramId.value;
    if (id == null) throw StateError('Select a program first.');

    if (programType.value == 'class') {
      final String classId = selectedClass.value ?? '';
      final bool senior = classId == '11th' || classId == '12th';
      return <String, dynamic>{
        'programType': 'class',
        'title': selectedProgramTitle.value ?? 'Class $classId',
        'classId': classId,
        'stream': senior ? selectedStream.value : null,
        'courseId': null,
      };
    }

    final Map<String, dynamic> course = courses.firstWhere(
          (item) => item['id'] == id,
      orElse: () => <String, dynamic>{},
    );
    return <String, dynamic>{
      'programType': 'course',
      'title': selectedProgramTitle.value ?? course['title'] ?? '',
      'classId': null,
      'stream': null,
      'courseId': id,
    };
  }

  /// Clears subject/chapter/topic choices when the class, stream or course changes.
  void resetAfterProgramSelection() {
    _clearHierarchy();
  }

  void _clearHierarchy({bool keepProgram = false}) {
    selectedClassCatalogSubjectId.value = null;
    subjects.clear();
    chapters.clear();
    topics.clear();
    uploadedMaterials.clear();
    selectedSubjectId.value = null;
    selectedSubjectTitle.value = null;
    selectedChapterId.value = null;
    selectedChapterTitle.value = null;
    selectedTopicId.value = null;
    selectedTopicTitle.value = null;
    pyqUploadScope.value = 'chapter';
    if (!keepProgram) {
      selectedProgramId.value = null;
      selectedProgramTitle.value = null;
    }
  }

  // ---------------------------------------------------------------------------
  // MATERIAL TYPE, FORMAT AND FILE PICKING
  // ---------------------------------------------------------------------------

  void changeMaterialType(String value) {
    materialType.value = value;
    if (value != 'pyq') {
      pyqUploadScope.value = 'chapter';
    }
    selectedAttachment.value = null;
    selectedAttachmentName.value = '';
    selectedVideoThumbnail.value = null;
    selectedVideoThumbnailName.value = '';
    if (value == 'videos') {
      contentFormat.value = 'video_url';
    } else if (value == 'mcq' || value == 'test_series') {
      contentFormat.value = 'text';
    } else if (contentFormat.value == 'video_url' ||
        contentFormat.value == 'video_file') {
      contentFormat.value = 'text';
    }
  }

  void changeContentFormat(String value) {
    contentFormat.value = value;
    selectedAttachment.value = null;
    selectedAttachmentName.value = '';
  }

  Future<void> pickAttachment() async {
    try {
      isPickingAttachment.value = true;
      final bool isPdf = contentFormat.value == 'pdf';
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: isPdf ? FileType.custom : FileType.video,
        allowedExtensions: isPdf ? <String>['pdf'] : null,
        allowMultiple: false,
        withData: false,
      );
      if (result == null || result.files.single.path == null) return;

      final PlatformFile picked = result.files.single;
      selectedAttachment.value = File(picked.path!);
      selectedAttachmentName.value = picked.name;
    } catch (error) {
      _showError('Could not select file', error);
    } finally {
      isPickingAttachment.value = false;
    }
  }

  /// Selects and crops a video cover image to an exact 16:9 frame.
  Future<void> pickVideoThumbnail() async {
    try {
      isPickingVideoThumbnail.value = true;
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: false,
      );
      if (result == null || result.files.single.path == null) return;

      final CroppedFile? cropped = await ImageCropper().cropImage(
        sourcePath: result.files.single.path!,
        aspectRatio: const CropAspectRatio(ratioX: 16, ratioY: 9),
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 88,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop video cover',
            toolbarColor: const Color(0xFF704321),
            toolbarWidgetColor: const Color(0xFFFFFFFF),
            activeControlsWidgetColor: const Color(0xFFC49A5A),
            lockAspectRatio: true,
            hideBottomControls: false,
          ),
          IOSUiSettings(
            title: 'Crop video cover',
            aspectRatioLockEnabled: true,
          ),
        ],
      );
      if (cropped == null) return;

      selectedVideoThumbnail.value = File(cropped.path);
      selectedVideoThumbnailName.value = 'Video cover • 16:9';
    } catch (error) {
      _showError('Could not select video cover', error);
    } finally {
      isPickingVideoThumbnail.value = false;
    }
  }

  void addQuestionDraft() {
    questionDrafts.add(StudyQuestionDraft());
  }

  void addMcqDraft() {
    mcqDrafts.add(StudyMcqDraft());
  }

  void addTestSeriesQuestionDraft() {
    testSeriesQuestionDrafts.add(TestSeriesQuestionDraft());
  }

  void removeTestSeriesQuestionDraft(int index) {
    if (testSeriesQuestionDrafts.length <= 1 ||
        index < 0 || index >= testSeriesQuestionDrafts.length) return;
    final TestSeriesQuestionDraft draft = testSeriesQuestionDrafts.removeAt(index);
    draft.dispose();
  }

  void removeMcqDraft(int index) {
    if (mcqDrafts.length <= 1 || index < 0 || index >= mcqDrafts.length) return;
    final StudyMcqDraft draft = mcqDrafts.removeAt(index);
    draft.dispose();
  }

  void removeQuestionDraft(int index) {
    if (questionDrafts.length <= 1 || index < 0 || index >= questionDrafts.length) {
      return;
    }
    final StudyQuestionDraft draft = questionDrafts.removeAt(index);
    draft.dispose();
  }

  bool _isValidYouTubeUrl(String value) {
    final Uri? uri = Uri.tryParse(value.trim());
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      return false;
    }
    final String host = uri.host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');
    return host == 'youtube.com' ||
        host == 'm.youtube.com' ||
        host == 'youtu.be' ||
        host == 'youtube-nocookie.com';
  }

  Future<void> saveMaterial() async {
    if (isSavingMaterial.value) return;

    final String? programId = selectedProgramId.value;
    final String? subjectId = selectedSubjectId.value;
    final String? chapterId = selectedChapterId.value;
    final bool subjectWisePyq = isSubjectWisePyq;
    final String title = materialTitleController.text.trim();

    if (programId == null || subjectId == null) {
      _message('Complete the study path', 'Select a class/course and subject first.');
      return;
    }
    if (!subjectWisePyq && chapterId == null) {
      _message('Select a chapter', 'Choose a chapter before uploading chapter-wise material.');
      return;
    }
    if (materialType.value != 'pyq' && chapterId == null) {
      _message('Select a chapter', 'Choose a chapter before uploading this material type.');
      return;
    }
    int? paperYear;
    if (subjectWisePyq) {
      final String rawYear = paperYearController.text.trim();
      paperYear = int.tryParse(rawYear);
      if (rawYear.length != 4 || paperYear == null || paperYear < 1900 ||
          paperYear > DateTime.now().year) {
        _message('Valid paper year required',
            'Enter the four-digit exam year, for example 2024.');
        return;
      }
    }
    if (title.isEmpty) {
      _message('Material title required', 'Enter a title for this study material.');
      return;
    }

    final String format = contentFormat.value;
    final bool hasAttachment = selectedAttachment.value != null;
    final List<Map<String, dynamic>> questions = <Map<String, dynamic>>[];

    if (format == 'pdf' && !hasAttachment) {
      _message('PDF required', 'Choose a PDF file before saving.');
      return;
    }

    int? testDurationMinutes;
    int? testTotalMarks;
    if (isTestSeriesType && format == 'text') {
      testDurationMinutes = int.tryParse(testDurationController.text.trim());
      testTotalMarks = int.tryParse(testTotalMarksController.text.trim());
      if (testDurationMinutes == null || testDurationMinutes < 1) {
        _message('Duration required', 'Enter the test duration in minutes.');
        return;
      }
      if (testTotalMarks == null || testTotalMarks < 1) {
        _message('Total marks required', 'Enter the total marks for this test.');
        return;
      }
      for (int index = 0; index < testSeriesQuestionDrafts.length; index++) {
        final TestSeriesQuestionDraft draft = testSeriesQuestionDrafts[index];
        final int? marks = int.tryParse(draft.marks.text.trim());
        if (draft.question.text.trim().isEmpty || marks == null || marks < 1) {
          _message('Complete the question',
              'Enter the question and valid marks for Question ${index + 1}.');
          return;
        }
        questions.add(draft.toMap());
      }
    } else if (format == 'text' && isMcqType) {
      for (int index = 0; index < mcqDrafts.length; index++) {
        final StudyMcqDraft draft = mcqDrafts[index];
        if (draft.question.text.trim().isEmpty ||
            draft.options.any((option) => option.text.trim().isEmpty)) {
          _message('Complete the MCQ', 'Enter the question and all four options for Question ${index + 1}.');
          return;
        }
        questions.add(<String, dynamic>{
          ...draft.toMap(),
          'questionType': 'mcq',
        });
      }
    } else if (format == 'text' && isQuestionType) {
      for (int index = 0; index < questionDrafts.length; index++) {
        final StudyQuestionDraft draft = questionDrafts[index];
        if (draft.question.text.trim().isEmpty || draft.answer.text.trim().isEmpty) {
          _message('Question and answer required', 'Complete both fields for Question ${index + 1}.');
          return;
        }
        questions.add(draft.toMap(
          includeYear: materialType.value == 'pyq' && !subjectWisePyq,
        ));
      }
    } else if (format == 'text' && !isQuestionType && !isMcqType &&
        textContentController.text.trim().isEmpty) {
      _message('Content required', 'Write the material content before saving.');
      return;
    }

    if (materialType.value == 'videos') {
      final String url = videoUrlController.text.trim();
      if (!_isValidYouTubeUrl(url)) {
        _message('YouTube link required', 'Paste a valid youtube.com or youtu.be video link.');
        return;
      }
      if (selectedVideoThumbnail.value == null) {
        _message('Video cover required', 'Choose and crop a 16:9 cover image for this video.');
        return;
      }
    }
    if (format == 'video_file' && !hasAttachment) {
      _message('Video file required', 'Choose a video file before saving.');
      return;
    }

    final String homeOrderText = homeOrderController.text.trim();
    final int? requestedHomeOrder = homeOrderText.isEmpty ? null : int.tryParse(homeOrderText);
    if (homeOrderText.isNotEmpty && (requestedHomeOrder == null || requestedHomeOrder < 1)) {
      _message('Invalid Home priority', 'Enter a whole number greater than or equal to 1, or leave it blank for automatic ordering.');
      return;
    }

    // Keep a snapshot for the optional manual notification action.
    // This is populated only after Firebase confirms the upload succeeded.
    final String savedProgramType = programType.value;
    final String savedClassName = selectedClass.value ?? '';
    final String? savedStream = needsStream ? selectedStream.value : null;
    final String savedMaterialType = materialType.value;
    final String savedSubjectTitle = selectedSubjectTitle.value ?? '';
    final String? savedChapterTitle =
    subjectWisePyq ? null : selectedChapterTitle.value;
    final String? savedTopicTitle =
    subjectWisePyq ? null : selectedTopicTitle.value;
    final bool savedIsPublished = isPublished.value;

    try {
      isSavingMaterial.value = true;
      lastSavedMaterial.value = null;
      await _firebase.createMaterial(
        program: _currentProgramMap(),
        programId: programId,
        subjectId: subjectId,
        subjectTitle: selectedSubjectTitle.value ?? '',
        chapterId: subjectWisePyq ? null : chapterId,
        chapterTitle: subjectWisePyq ? null : selectedChapterTitle.value,
        topicId: subjectWisePyq ? null : selectedTopicId.value,
        topicTitle: subjectWisePyq ? null : selectedTopicTitle.value,
        materialType: materialType.value,
        materialScope: subjectWisePyq ? 'subject' : 'chapter',
        paperYear: paperYear,
        contentFormat: format,
        title: title,
        description: materialDescriptionController.text,
        textContent: format == 'text' && !isQuestionType && !isMcqType && !isTestSeriesType
            ? textContentController.text
            : '',
        questions: questions,
        durationMinutes: isTestSeriesType && format == 'text' ? testDurationMinutes : null,
        totalMarks: isTestSeriesType && format == 'text' ? testTotalMarks : null,
        videoUrl: materialType.value == 'videos' ? videoUrlController.text : '',
        thumbnail: materialType.value == 'videos' ? selectedVideoThumbnail.value : null,
        attachment: hasAttachment ? selectedAttachment.value : null,
        isPublished: isPublished.value,
        showOnHome: showOnHome.value,
        homeOrder: requestedHomeOrder,
      );

      lastSavedMaterial.value = <String, dynamic>{
        'programType': savedProgramType,
        'className': savedClassName,
        'stream': savedStream,
        'materialType': savedMaterialType,
        'title': title,
        'subjectTitle': savedSubjectTitle,
        'chapterTitle': savedChapterTitle,
        'topicTitle': savedTopicTitle,
        'materialScope': subjectWisePyq ? 'subject' : 'chapter',
        'isPublished': savedIsPublished,
        'notificationEligible': savedProgramType == 'class' &&
            savedIsPublished &&
            const <String>{'videos', 'pyq', 'test_series'}
                .contains(savedMaterialType),
      };

      materialTitleController.clear();
      materialDescriptionController.clear();
      textContentController.clear();
      videoUrlController.clear();
      testDurationController.clear();
      testTotalMarksController.clear();
      paperYearController.clear();
      homeOrderController.clear();
      showOnHome.value = true;
      selectedAttachment.value = null;
      selectedAttachmentName.value = '';
      selectedVideoThumbnail.value = null;
      selectedVideoThumbnailName.value = '';
      _resetQuestionDrafts();
      _resetMcqDrafts();
      _resetTestSeriesQuestionDrafts();
      await loadMaterials();
      _message(
        isPublished.value ? 'Material published' : 'Material saved as draft',
        subjectWisePyq
            ? 'The ${paperYear ?? ''} paper has been saved under ${selectedSubjectTitle.value}.'
            : 'The material has been saved under ${selectedChapterTitle.value}.',
      );
    } catch (error) {
      _showError('Could not save study material', error);
    } finally {
      isSavingMaterial.value = false;
    }
  }

  void _resetQuestionDrafts() {
    for (final StudyQuestionDraft draft in questionDrafts) {
      draft.dispose();
    }
    questionDrafts.assignAll(<StudyQuestionDraft>[StudyQuestionDraft()]);
  }

  void _resetMcqDrafts() {
    for (final StudyMcqDraft draft in mcqDrafts) {
      draft.dispose();
    }
    mcqDrafts.assignAll(<StudyMcqDraft>[StudyMcqDraft()]);
  }

  void _resetTestSeriesQuestionDrafts() {
    for (final TestSeriesQuestionDraft draft in testSeriesQuestionDrafts) {
      draft.dispose();
    }
    testSeriesQuestionDrafts.assignAll(<TestSeriesQuestionDraft>[TestSeriesQuestionDraft()]);
  }

  // ---------------------------------------------------------------------------
  // MATERIAL LIST / PUBLISH / DELETE
  // ---------------------------------------------------------------------------

  Future<void> loadMaterials() async {
    final String? chapterId = selectedChapterId.value;
    final String? subjectId = selectedSubjectId.value;
    if (isSubjectWisePyq) {
      if (subjectId == null) {
        uploadedMaterials.clear();
        return;
      }
    } else if (chapterId == null) {
      uploadedMaterials.clear();
      return;
    }
    try {
      isLoadingMaterials.value = true;
      uploadedMaterials.assignAll(await _firebase.getMaterials(
        chapterId: isSubjectWisePyq ? null : chapterId,
        subjectId: isSubjectWisePyq ? subjectId : null,
        topicId: isSubjectWisePyq ? null : selectedTopicId.value,
      ));
    } catch (error) {
      _showError('Could not load uploaded materials', error);
    } finally {
      isLoadingMaterials.value = false;
    }
  }

  // ---------------------------------------------------------------------------
  // ADMIN EDIT ACTIONS. Existing document IDs and collection relationships stay
  // unchanged; the Firebase service also refreshes denormalised parent titles.
  // ---------------------------------------------------------------------------

  Future<bool> editCourse(
      Map<String, dynamic> course, {
        required String title,
        required String description,
        required bool showOnHome,
        required int homeOrder,
      }) async {
    final String id = (course['id'] ?? '').toString();
    if (id.isEmpty) return false;
    try {
      await _firebase.updateCourse(
        programId: id,
        title: title,
        description: description,
        showOnHome: showOnHome,
        homeOrder: homeOrder,
      );
      await loadCourses();
      if (selectedProgramId.value == id) {
        selectedProgramTitle.value = title.trim();
        await _loadSubjects();
      }
      _message('Course updated', 'Course details and Home priority were saved.');
      return true;
    } catch (error) {
      _showError('Could not update course', error);
      return false;
    }
  }

  Future<bool> editSubject(
      Map<String, dynamic> subject, {
        required String title,
        required int sortOrder,
        required bool showOnHome,
        required int homeOrder,
      }) async {
    final String id = (subject['id'] ?? '').toString();
    final String programId = (subject['programId'] ?? selectedProgramId.value ?? '').toString();
    if (id.isEmpty || programId.isEmpty) return false;
    try {
      await _firebase.updateSubject(
        subjectId: id,
        programId: programId,
        title: title,
        sortOrder: sortOrder,
        showOnHome: showOnHome,
        homeOrder: homeOrder,
      );
      await _loadSubjects();
      if (selectedSubjectId.value == id) {
        selectedSubjectTitle.value = title.trim();
        await _loadChapters();
        if (selectedChapterId.value != null) {
          await _loadTopics();
          await loadMaterials();
        }
      }
      _message('Subject updated', 'Subject name and Home priority were saved.');
      return true;
    } catch (error) {
      _showError('Could not update subject', error);
      return false;
    }
  }

  Future<bool> editChapter(
      Map<String, dynamic> chapter, {
        required String title,
        required int sortOrder,
      }) async {
    final String id = (chapter['id'] ?? '').toString();
    final String subjectId = (chapter['subjectId'] ?? selectedSubjectId.value ?? '').toString();
    if (id.isEmpty || subjectId.isEmpty) return false;
    try {
      await _firebase.updateChapter(
        chapterId: id,
        subjectId: subjectId,
        title: title,
        sortOrder: sortOrder,
      );
      await _loadChapters();
      if (selectedChapterId.value == id) {
        selectedChapterTitle.value = title.trim();
        await _loadTopics();
        await loadMaterials();
      }
      _message('Chapter updated', 'Chapter name and order were saved.');
      return true;
    } catch (error) {
      _showError('Could not update chapter', error);
      return false;
    }
  }

  Future<bool> editTopic(
      Map<String, dynamic> topic, {
        required String title,
        required int sortOrder,
      }) async {
    final String id = (topic['id'] ?? '').toString();
    final String chapterId = (topic['chapterId'] ?? selectedChapterId.value ?? '').toString();
    if (id.isEmpty || chapterId.isEmpty) return false;
    try {
      await _firebase.updateTopic(
        topicId: id,
        chapterId: chapterId,
        title: title,
        sortOrder: sortOrder,
      );
      await _loadTopics();
      if (selectedTopicId.value == id) {
        selectedTopicTitle.value = title.trim();
        await loadMaterials();
      }
      _message('Topic updated', 'Topic name and order were saved.');
      return true;
    } catch (error) {
      _showError('Could not update topic', error);
      return false;
    }
  }

  Future<bool> editMaterial(
      Map<String, dynamic> material, {
        required String title,
        required String description,
        required bool showOnHome,
        required int homeOrder,
        String? videoUrl,
      }) async {
    final String id = (material['id'] ?? '').toString();
    if (id.isEmpty) return false;
    if (homeOrder < 1) {
      _message('Invalid Home priority', 'Home priority must be 1 or greater.');
      return false;
    }
    if (videoUrl != null && !videoUrl.startsWith('https://') && !videoUrl.startsWith('http://')) {
      _message('Invalid video URL', 'Enter a valid https:// or http:// video URL.');
      return false;
    }
    try {
      await _firebase.updateMaterialDetails(
        materialId: id,
        title: title,
        description: description,
        showOnHome: showOnHome,
        homeOrder: homeOrder,
        videoUrl: videoUrl,
      );
      final int index = uploadedMaterials.indexWhere((item) => item['id'] == id);
      if (index >= 0) {
        uploadedMaterials[index] = <String, dynamic>{
          ...uploadedMaterials[index],
          'title': title.trim(),
          'description': description.trim(),
          'showOnHome': showOnHome,
          'homeOrder': homeOrder,
          if (videoUrl != null) 'videoUrl': videoUrl.trim(),
        };
      }
      _message('Material updated', 'Material details and Home priority were saved.');
      return true;
    } catch (error) {
      _showError('Could not update material', error);
      return false;
    }
  }

  Future<void> togglePublished(Map<String, dynamic> material, bool value) async {
    try {
      await _firebase.updateMaterialPublished(
        materialId: (material['id'] ?? '').toString(),
        isPublished: value,
      );
      final int index = uploadedMaterials.indexWhere((item) => item['id'] == material['id']);
      if (index >= 0) {
        uploadedMaterials[index] = <String, dynamic>{...uploadedMaterials[index], 'isPublished': value};
      }
      _message(value ? 'Material published' : 'Material moved to draft', 'Student app visibility has been updated.');
    } catch (error) {
      _showError('Could not update publishing status', error);
    }
  }

  Future<void> deleteMaterial(Map<String, dynamic> material) async {
    final String id = (material['id'] ?? '').toString();
    if (id.isEmpty) return;
    try {
      await _firebase.deleteMaterial(
        materialId: id,
        filePath: (material['filePath'] ?? '').toString(),
        thumbnailPath: (material['thumbnailPath'] ?? '').toString(),
      );
      uploadedMaterials.removeWhere((item) => item['id'] == id);
      _message('Material deleted', 'The material and its uploaded file were removed.');
    } catch (error) {
      _showError('Could not delete material', error);
    }
  }

  // ---------------------------------------------------------------------------
  // HELPERS / CLEANUP
  // ---------------------------------------------------------------------------

  void _message(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(14),
      duration: const Duration(seconds: 3),
    );
  }

  void _showError(String title, Object error) {
    debugPrint('$title: $error');
    Get.snackbar(
      title,
      error.toString().replaceFirst('Exception: ', ''),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(14),
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void onClose() {
    for (final TextEditingController textController in <TextEditingController>[
      courseNameController,
      courseDescriptionController,
      subjectNameController,
      chapterNameController,
      topicNameController,
      materialTitleController,
      materialDescriptionController,
      textContentController,
      videoUrlController,
      testDurationController,
      testTotalMarksController,
      paperYearController,
      homeOrderController,
    ]) {
      textController.dispose();
    }
    for (final StudyQuestionDraft draft in questionDrafts) {
      draft.dispose();
    }
    for (final StudyMcqDraft draft in mcqDrafts) {
      draft.dispose();
    }
    for (final TestSeriesQuestionDraft draft in testSeriesQuestionDrafts) {
      draft.dispose();
    }
    super.onClose();
  }
}
