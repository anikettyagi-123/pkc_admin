import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../firebase/announcemt_firenase.dart';



class AnnouncementController extends GetxController {
  AnnouncementController({AnnouncementFirebase? service})
      : _firebase = service ?? AnnouncementFirebase();

  final AnnouncementFirebase _firebase;
  final ImagePicker _imagePicker = ImagePicker();

  final RxList<Map<String, dynamic>> announcements =
      <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxBool isPickingImage = false.obs;
  final RxBool isActive = true.obs;

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final orderController = TextEditingController(text: '1');

  final Rxn<File> selectedBanner = Rxn<File>();
  final RxString selectedBannerName = ''.obs;
  final RxnString editingId = RxnString();
  final RxnString editingImageUrl = RxnString();

  bool get isEditing => editingId.value != null;

  @override
  void onInit() {
    super.onInit();
    loadAnnouncements();
  }

  Future<void> loadAnnouncements() async {
    try {
      isLoading.value = true;
      announcements.assignAll(await _firebase.getAnnouncements());
    } catch (error) {
      _showError('Could not load announcements', error);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pickBanner() async {
    if (isPickingImage.value) return;

    try {
      isPickingImage.value = true;
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );
      if (picked == null) return;

      final cropped = await ImageCropper().cropImage(
        sourcePath: picked.path,
        aspectRatio: const CropAspectRatio(ratioX: 16, ratioY: 9),
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 90,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop announcement banner',
            toolbarColor: const Color(0xFF704321),
            toolbarWidgetColor: Colors.white,
            activeControlsWidgetColor: const Color(0xFFC49A5A),
            lockAspectRatio: true,
          ),
          IOSUiSettings(
            title: 'Crop announcement banner',
            aspectRatioLockEnabled: true,
          ),
        ],
      );

      if (cropped == null) return;
      selectedBanner.value = File(cropped.path);
      selectedBannerName.value = 'Cropped 16:9 banner';
    } catch (error) {
      _showError('Could not select banner', error);
    } finally {
      isPickingImage.value = false;
    }
  }

  void editAnnouncement(Map<String, dynamic> item) {
    editingId.value = (item['id'] ?? '').toString();
    editingImageUrl.value = (item['imageUrl'] ?? '').toString();
    titleController.text = (item['title'] ?? '').toString();
    descriptionController.text = (item['description'] ?? '').toString();
    orderController.text = (item['order'] ?? 1).toString();
    isActive.value = item['isActive'] != false;
    selectedBanner.value = null;
    selectedBannerName.value = '';
  }

  Future<void> saveAnnouncement() async {
    if (isSaving.value) return;

    final title = titleController.text.trim();
    final description = descriptionController.text.trim();
    final order = int.tryParse(orderController.text.trim());

    if (title.isEmpty) {
      _message('Title required', 'Enter an announcement title.');
      return;
    }
    if (description.isEmpty) {
      _message('Description required', 'Enter an announcement description.');
      return;
    }
    if (order == null || order < 1) {
      _message('Invalid queue order', 'Enter an order of 1 or greater.');
      return;
    }
    if (selectedBanner.value == null &&
        (editingImageUrl.value ?? '').isEmpty) {
      _message('Banner required', 'Choose a 16:9 announcement banner.');
      return;
    }

    try {
      isSaving.value = true;
      await _firebase.saveAnnouncement(
        announcementId: editingId.value,
        title: title,
        description: description,
        order: order,
        isActive: isActive.value,
        bannerImage: selectedBanner.value,
      );

      clearForm();
      await loadAnnouncements();
      _message('Announcement saved', 'Your announcement has been saved.');
    } catch (error) {
      _showError('Could not save announcement', error);
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> toggleAnnouncement(
      Map<String, dynamic> item,
      bool value,
      ) async {
    final id = (item['id'] ?? '').toString();
    if (id.isEmpty) return;

    try {
      await _firebase.setAnnouncementActive(id, value);
      await loadAnnouncements();
      _message(
        'Status updated',
        value
            ? 'This announcement is now active. Other announcements were disabled.'
            : 'Announcement disabled.',
      );
    } catch (error) {
      _showError('Could not update announcement', error);
    }
  }

  Future<void> deleteAnnouncement(Map<String, dynamic> item) async {
    final id = (item['id'] ?? '').toString();
    if (id.isEmpty) return;

    try {
      await _firebase.deleteAnnouncement(
        id: id,
        imagePath: (item['imagePath'] ?? '').toString(),
      );
      announcements.removeWhere((element) => element['id'] == id);
      if (editingId.value == id) clearForm();
      _message('Announcement deleted', 'The announcement and its banner were removed.');
    } catch (error) {
      _showError('Could not delete announcement', error);
    }
  }

  void clearForm() {
    titleController.clear();
    descriptionController.clear();
    orderController.text = '1';
    selectedBanner.value = null;
    selectedBannerName.value = '';
    editingId.value = null;
    editingImageUrl.value = null;
    isActive.value = true;
  }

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
      duration: const Duration(seconds: 5),
    );
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    orderController.dispose();
    super.onClose();
  }
}
