import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../firebase/curusol_firebase.dart';



class CarouselStudentDraft {
  CarouselStudentDraft({
    String name = '',
    String result = '',
    String className = '',
    String year = '',
  })  : name = TextEditingController(text: name),
        result = TextEditingController(text: result),
        className = TextEditingController(text: className),
        year = TextEditingController(text: year);

  final TextEditingController name;
  final TextEditingController result;
  final TextEditingController className;
  final TextEditingController year;

  Map<String, dynamic> toMap() => {
    'name': name.text.trim(),
    'result': result.text.trim(),
    'class': className.text.trim(),
    'year': year.text.trim(),
  };

  void dispose() {
    name.dispose();
    result.dispose();
    className.dispose();
    year.dispose();
  }
}

class CarouselController extends GetxController {
  CarouselController({CarouselFirebase? service})
      : _firebase = service ?? CarouselFirebase();

  final CarouselFirebase _firebase;
  final ImagePicker _imagePicker = ImagePicker();

  static const List<String> types = ['announcement', 'teacher', 'topper'];

  final RxString selectedType = 'announcement'.obs;
  final RxList<Map<String, dynamic>> items = <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxBool isPickingImage = false.obs;

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final subjectController = TextEditingController();
  final orderController = TextEditingController(text: '1');

  final Rxn<File> selectedImage = Rxn<File>();
  final RxString selectedImageName = ''.obs;
  final RxList<CarouselStudentDraft> students =
      <CarouselStudentDraft>[CarouselStudentDraft()].obs;

  final RxnString editingId = RxnString();
  final RxnString editingImageUrl = RxnString();
  final RxBool isActive = true.obs;

  bool get isEditing => editingId.value != null;
  bool get isAnnouncement => selectedType.value == 'announcement';
  bool get isTeacher => selectedType.value == 'teacher';
  bool get isTopper => selectedType.value == 'topper';

  @override
  void onInit() {
    super.onInit();
    loadItems();
  }

  Future<void> loadItems() async {
    try {
      isLoading.value = true;
      items.assignAll(await _firebase.getItems());
    } catch (error) {
      _showError('Could not load carousel items', error);
    } finally {
      isLoading.value = false;
    }
  }

  void changeType(String type) {
    if (!types.contains(type)) return;
    selectedType.value = type;
    clearForm();
  }



  Future<void> pickImage() async {
    if (isPickingImage.value) return;

    try {
      isPickingImage.value = true;

      final XFile? picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );

      if (picked == null) return;

      if (isTeacher) {
        // Accept any image format for teacher portraits.
        selectedImage.value = File(picked.path);
        selectedImageName.value = picked.name;
      } else {
        final cropped = await ImageCropper().cropImage(
          sourcePath: picked.path,
          aspectRatio: const CropAspectRatio(ratioX: 16, ratioY: 9),
          compressFormat: ImageCompressFormat.jpg,
          compressQuality: 90,
          uiSettings: [
            AndroidUiSettings(
              toolbarTitle: 'Crop 16:9 banner',
              toolbarColor: const Color(0xFF704321),
              toolbarWidgetColor: Colors.white,
              activeControlsWidgetColor: const Color(0xFFC49A5A),
              lockAspectRatio: true,
            ),
            IOSUiSettings(
              title: 'Crop 16:9 banner',
              aspectRatioLockEnabled: true,
            ),
          ],
        );

        if (cropped == null) return;

        selectedImage.value = File(cropped.path);
        selectedImageName.value = 'Cropped 16:9 banner';
      }
    } catch (error) {
      _showError('Could not select image', error);
    } finally {
      isPickingImage.value = false;
    }
  }



  void addStudent() => students.add(CarouselStudentDraft());

  void removeStudent(int index) {
    if (students.length <= 1 || index < 0 || index >= students.length) return;
    students.removeAt(index).dispose();
  }

  void editItem(Map<String, dynamic> item) {
    final type = (item['type'] ?? 'announcement').toString();
    changeType(type);
    editingId.value = (item['id'] ?? '').toString();
    editingImageUrl.value = (item['imageUrl'] ?? '').toString();
    titleController.text = (item['title'] ?? '').toString();
    descriptionController.text = (item['description'] ?? '').toString();
    subjectController.text = (item['subject'] ?? '').toString();
    orderController.text = (item['order'] ?? 1).toString();
    isActive.value = item['isActive'] != false;
    selectedImage.value = null;
    selectedImageName.value = '';

    if (isTopper) {
      _clearStudents();
      final saved = item['students'];
      if (saved is List && saved.isNotEmpty) {
        students.assignAll(saved.map((entry) {
          final map = Map<String, dynamic>.from(entry as Map);
          return CarouselStudentDraft(
            name: (map['name'] ?? '').toString(),
            result: (map['result'] ?? '').toString(),
            className: (map['class'] ?? '').toString(),
            year: (map['year'] ?? '').toString(),
          );
        }));
      } else {
        students.add(CarouselStudentDraft());
      }
    }
  }

  Future<void> saveItem() async {
    if (isSaving.value) return;
    final title = titleController.text.trim();
    final order = int.tryParse(orderController.text.trim());
    if (title.isEmpty) {
      _message('Title required', 'Enter a title before saving.');
      return;
    }
    if (order == null || order < 1) {
      _message('Invalid queue order', 'Enter an order of 1 or greater.');
      return;
    }
    if (selectedImage.value == null &&
        (editingImageUrl.value ?? '').isEmpty) {
      _message('Image required', 'Choose an image for this carousel item.');
      return;
    }

    final Map<String, dynamic> data = {
      'title': title,
      'description': descriptionController.text.trim(),
      'order': order,
      'isActive': isActive.value,
    };

    if (isTeacher) {
      if (subjectController.text.trim().isEmpty) {
        _message('Subject required', 'Enter the teacher subject.');
        return;
      }
      data['name'] = title;
      data['subject'] = subjectController.text.trim();
    }

    if (isTopper) {
      final records = <Map<String, dynamic>>[];
      for (var i = 0; i < students.length; i++) {
        final draft = students[i];
        if (draft.name.text.trim().isEmpty ||
            draft.result.text.trim().isEmpty ||
            draft.className.text.trim().isEmpty ||
            draft.year.text.trim().isEmpty) {
          _message('Incomplete student details',
              'Complete name, marks/percentage, class and year for student ${i + 1}.');
          return;
        }
        records.add(draft.toMap());
      }
      data['students'] = records;
    }

    try {
      isSaving.value = true;
      await _firebase.saveItem(
        itemId: editingId.value,
        type: selectedType.value,
        data: data,
        image: selectedImage.value,
        replaceActiveAnnouncement: isAnnouncement && isActive.value,
      );
      clearForm();
      await loadItems();
      _message('Carousel item saved', 'Your ${selectedType.value} item has been saved.');
    } catch (error) {
      _showError('Could not save carousel item', error);
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> toggleItem(Map<String, dynamic> item, bool value) async {
    final id = (item['id'] ?? '').toString();
    if (id.isEmpty) return;
    try {
      await _firebase.updateActive(id, value);
      await loadItems();
      _message('Status updated', value ? 'Carousel item enabled.' : 'Carousel item disabled.');
    } catch (error) {
      _showError('Could not update status', error);
    }
  }

  Future<void> deleteItem(Map<String, dynamic> item) async {
    final id = (item['id'] ?? '').toString();
    if (id.isEmpty) return;
    try {
      await _firebase.deleteItem(
        id,
        imagePath: (item['imagePath'] ?? '').toString(),
      );
      items.removeWhere((element) => element['id'] == id);
      if (editingId.value == id) clearForm();
      _message('Item deleted', 'The carousel record and stored image were deleted.');
    } catch (error) {
      _showError('Could not delete item', error);
    }
  }

  void clearForm() {
    titleController.clear();
    descriptionController.clear();
    subjectController.clear();
    orderController.text = '1';
    selectedImage.value = null;
    selectedImageName.value = '';
    editingId.value = null;
    editingImageUrl.value = null;
    isActive.value = true;
    _clearStudents();
    students.add(CarouselStudentDraft());
  }

  void _clearStudents() {
    for (final draft in students) {
      draft.dispose();
    }
    students.clear();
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
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    subjectController.dispose();
    orderController.dispose();
    _clearStudents();
    super.onClose();
  }
}
