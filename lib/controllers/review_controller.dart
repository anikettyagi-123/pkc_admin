import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../firebase/review_firebase.dart';


class StudentReviewController extends GetxController {
  StudentReviewController({StudentReviewFirebase? service})
      : _firebase = service ?? StudentReviewFirebase();

  final StudentReviewFirebase _firebase;
  final ImagePicker _picker = ImagePicker();

  static const List<String> classOptions = StudentReviewFirebase.classOptions;
  static const List<String> streamOptions = StudentReviewFirebase.streamOptions;

  final RxString selectedClass = '10th'.obs;
  final RxnString selectedStream = RxnString();
  final RxList<Map<String, dynamic>> reviews =
      <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController reviewController = TextEditingController();
  final Rxn<File> selectedPortrait = Rxn<File>();
  final RxBool isActive = true.obs;
  final RxInt sortOrder = 1.obs;
  final RxnString editingReviewId = RxnString();
  final RxString existingImageUrl = ''.obs;
  final RxString existingImagePath = ''.obs;

  bool get needsStream =>
      selectedClass.value == '11th' || selectedClass.value == '12th';

  String get currentProgramId => _firebase.programId(
    selectedClass.value,
    stream: selectedStream.value,
  );

  String get currentProgramTitle => _firebase.programTitle(
    selectedClass.value,
    stream: selectedStream.value,
  );

  @override
  void onInit() {
    super.onInit();
    loadReviews();
  }

  Future<void> selectClass(String value) async {
    selectedClass.value = value;
    if (!needsStream) selectedStream.value = null;
    clearForm();
    if (!needsStream || selectedStream.value != null) {
      await loadReviews();
    } else {
      reviews.clear();
    }
  }

  Future<void> selectStream(String value) async {
    selectedStream.value = value;
    clearForm();
    await loadReviews();
  }

  Future<void> loadReviews() async {
    if (needsStream && selectedStream.value == null) {
      reviews.clear();
      return;
    }
    isLoading.value = true;
    try {
      final result = await _firebase.getReviews(currentProgramId);
      reviews.assignAll(result);
    } catch (error) {
      Get.snackbar('Could not load reviews', error.toString(),
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pickPortrait() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 100,
      );
      if (picked != null) selectedPortrait.value = File(picked.path);
    } catch (error) {
      Get.snackbar('Image selection failed', error.toString(),
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  void editReview(Map<String, dynamic> review) {
    editingReviewId.value = review['id']?.toString();
    nameController.text = (review['studentName'] ?? '').toString();
    reviewController.text = (review['reviewText'] ?? '').toString();
    existingImageUrl.value = (review['studentImageUrl'] ?? '').toString();
    existingImagePath.value = (review['studentImagePath'] ?? '').toString();
    isActive.value = review['isActive'] != false;
    sortOrder.value = (review['sortOrder'] is num)
        ? (review['sortOrder'] as num).toInt().clamp(1, 3)
        : 1;
    selectedPortrait.value = null;
  }

  Future<void> saveReview() async {
    if (needsStream && selectedStream.value == null) {
      Get.snackbar('Select stream', 'Choose Science or Commerce first.');
      return;
    }
    if (nameController.text.trim().isEmpty ||
        reviewController.text.trim().isEmpty) {
      Get.snackbar('Missing details', 'Enter the student name and review.');
      return;
    }
    if (selectedPortrait.value == null && existingImageUrl.value.isEmpty) {
      Get.snackbar('Portrait required', 'Please choose a student image.');
      return;
    }

    final String? currentId = editingReviewId.value;
    if (currentId == null && reviews.length >= 3) {
      Get.snackbar('Row is full', 'Each class row can contain up to 3 students.');
      return;
    }

    final int selectedOrder = sortOrder.value;
    final bool orderTaken = reviews.any((item) =>
    item['id']?.toString() != currentId &&
        item['sortOrder'] == selectedOrder);
    if (orderTaken) {
      Get.snackbar('Order already used', 'Choose another position from 1 to 3.');
      return;
    }

    isSaving.value = true;
    try {
      await _firebase.saveReview(
        reviewId: currentId,
        programId: currentProgramId,
        programTitle: currentProgramTitle,
        classId: selectedClass.value,
        stream: selectedStream.value,
        studentName: nameController.text,
        reviewText: reviewController.text,
        isActive: isActive.value,
        sortOrder: selectedOrder,
        portrait: selectedPortrait.value,
        existingImageUrl: existingImageUrl.value,
        existingImagePath: existingImagePath.value,
      );
      clearForm();
      await loadReviews();
      Get.snackbar('Saved', 'Student review has been saved.',
          snackPosition: SnackPosition.BOTTOM);
    } catch (error) {
      Get.snackbar('Could not save review', error.toString(),
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> toggleActive(Map<String, dynamic> review, bool value) async {
    try {
      await _firebase.setReviewActive(
        reviewId: review['id'].toString(),
        isActive: value,
      );
      await loadReviews();
    } catch (error) {
      Get.snackbar('Update failed', error.toString());
    }
  }

  Future<void> changeOrder(Map<String, dynamic> review, int value) async {
    final bool taken = reviews.any((item) =>
    item['id'] != review['id'] && item['sortOrder'] == value);
    if (taken) {
      Get.snackbar('Position occupied', 'Another student already uses this position.');
      return;
    }
    try {
      await _firebase.updateReviewOrder(
        reviewId: review['id'].toString(),
        sortOrder: value,
      );
      await loadReviews();
    } catch (error) {
      Get.snackbar('Order update failed', error.toString());
    }
  }

  Future<void> deleteReview(Map<String, dynamic> review) async {
    try {
      await _firebase.deleteReview(
        reviewId: review['id'].toString(),
        imagePath: (review['studentImagePath'] ?? '').toString(),
      );
      if (editingReviewId.value == review['id']) clearForm();
      await loadReviews();
      Get.snackbar('Deleted', 'Student review removed.',
          snackPosition: SnackPosition.BOTTOM);
    } catch (error) {
      Get.snackbar('Delete failed', error.toString());
    }
  }

  void clearForm() {
    editingReviewId.value = null;
    nameController.clear();
    reviewController.clear();
    selectedPortrait.value = null;
    existingImageUrl.value = '';
    existingImagePath.value = '';
    isActive.value = true;
    final used = reviews.map((e) => e['sortOrder']).toSet();
    sortOrder.value = [1, 2, 3].firstWhere(
          (value) => !used.contains(value),
      orElse: () => 1,
    );
  }

  @override
  void onClose() {
    nameController.dispose();
    reviewController.dispose();
    super.onClose();
  }
}
