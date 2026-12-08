import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StudyMaterialController extends GetxController {
  final subjects = <String>[
    'Mathematics',
    'Science',
    'Physics',
    'Chemistry',
    'Biology',
    'English',
    'Hindi',
    'Accountancy',
    'Business Studies',
    'Economics',
    'Competitive Exams',
  ];

  final classes = <String>[
    'Class 8', 'Class 9', 'Class 10', 'Class 11', 'Class 12',
    'Competitive Exams',
  ];

  final selectedSubject = ''.obs;
  final selectedClass = ''.obs;
  final contentType = 'Full Chapter'.obs; // Full Chapter, Chapter-wise, Topic-wise
  final selectedChapter = ''.obs;
  final selectedTopic = ''.obs;

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final notesPath = ''.obs;
  final summaryPath = ''.obs;
  final videoPath = ''.obs;

  final isSubmitting = false.obs;

  bool get needsChapter => contentType.value != 'Full Chapter';
  bool get needsTopic => contentType.value == 'Topic-wise';

  void chooseSubject(String subject) {
    selectedSubject.value = subject;
    selectedClass.value = '';
    selectedChapter.value = '';
    selectedTopic.value = '';
    contentType.value = 'Full Chapter';
    titleController.clear();
    descriptionController.clear();
    notesPath.value = '';
    summaryPath.value = '';
    videoPath.value = '';
  }

  void setContentType(String value) {
    contentType.value = value;
    selectedChapter.value = '';
    selectedTopic.value = '';
  }

  void setFilePath(String kind, String? path) {
    if (path == null || path.trim().isEmpty) return;
    switch (kind) {
      case 'notes':
        notesPath.value = path;
        break;
      case 'summary':
        summaryPath.value = path;
        break;
      case 'video':
        videoPath.value = path;
        break;
    }
  }

  Future<void> submitMaterial() async {
    if (selectedClass.value.isEmpty) {
      Get.snackbar('Required', 'Please select a class or exam.');
      return;
    }
    if (needsChapter && selectedChapter.value.trim().isEmpty) {
      Get.snackbar('Required', 'Please enter/select a chapter.');
      return;
    }
    if (needsTopic && selectedTopic.value.trim().isEmpty) {
      Get.snackbar('Required', 'Please enter a topic.');
      return;
    }
    if (titleController.text.trim().isEmpty) {
      Get.snackbar('Required', 'Please enter a title for this study material.');
      return;
    }
    if (notesPath.value.isEmpty && summaryPath.value.isEmpty && videoPath.value.isEmpty) {
      Get.snackbar('Required', 'Add at least one: notes, summary, or video.');
      return;
    }

    // Firebase upload and persistence will be connected later.
    Get.snackbar(
      'Ready to connect',
      'The form is validated. Firebase upload will be connected later.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    super.onClose();
  }
}



