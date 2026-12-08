
import 'dart:io';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';



import '../Utils_global.dart';
import '../firebase/offline_centre_firebase.dart';

class CentreBatchDraft {
  final name = TextEditingController();
  final classes = <String>[].obs;
  final streams = <String>[].obs;
  final subjects = <String>[].obs;
  final timing = TextEditingController();
  final days = TextEditingController();
  final classesPerWeek = TextEditingController();
  final monthlyFee = TextEditingController();
  final notes = TextEditingController();

  Map<String, dynamic> toMap() => {
    'name': name.text.trim(),
    'classes': classes.toList(),
    'streams': streams.toList(),
    'subjects': subjects.toList(),
    'timing': timing.text.trim(),
    'days': days.text.trim(),
    'classesPerWeek': int.tryParse(classesPerWeek.text.trim()) ?? 0,
    'monthlyFee': double.tryParse(monthlyFee.text.trim()) ?? 0,
    'notes': notes.text.trim(),
  };

  void dispose() {
    name.dispose();
    timing.dispose();
    days.dispose();
    classesPerWeek.dispose();
    monthlyFee.dispose();
    notes.dispose();
  }
}

/// Holds stable controllers for each faculty member. Do not create these
/// TextEditingControllers inside a widget build method.
class FacultyDraft {
  FacultyDraft()
      : name = TextEditingController(),
        qualification = TextEditingController(),
        designation = TextEditingController(),
        experienceYears = TextEditingController(),
        bio = TextEditingController();

  final TextEditingController name;
  final TextEditingController qualification;
  final TextEditingController designation;
  final TextEditingController experienceYears;
  final TextEditingController bio;
  final RxList<String> subjects = <String>[].obs;
  String imageUrl = '';

  Map<String, dynamic> toMap(String imageUrl) => {
    'name': name.text.trim(),
    'qualification': qualification.text.trim(),
    'designation': designation.text.trim(),
    'experienceYears': int.tryParse(experienceYears.text.trim()) ?? 0,
    'bio': bio.text.trim(),
    'subjects': subjects.toList(),
    'imageUrl': imageUrl,
  };

  void dispose() {
    name.dispose();
    qualification.dispose();
    designation.dispose();
    experienceYears.dispose();
    bio.dispose();
  }
}

class OfflineCentreController extends GetxController {
  OfflineCentreController({OfflineCentreFirebase? service})
      : _service = service ?? OfflineCentreFirebase();

  final OfflineCentreFirebase _service;
  final Utils _utils = Utils();
  final formKey = GlobalKey<FormState>();

  final name = TextEditingController();
  final area = TextEditingController();
  final address = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final website = TextEditingController();
  final description = TextEditingController();
  final openingHours = TextEditingController();
  final latitude = TextEditingController();
  final longitude = TextEditingController();

  final classes = <String>[].obs;
  final streams = <String>[].obs;
  final subjects = <String>[].obs;
  final facilities = <String>[].obs;
  final faculty = <FacultyDraft>[].obs;
  final batches = <CentreBatchDraft>[].obs;

  // The primary cover image is required; up to four additional photos are allowed.
  final centreImage = Rxn<File>();
  final centreImageUrl = Rxn<String>();
  final centreGalleryImages = <File>[].obs;
  final centreGalleryImageUrls = <String>[].obs;
  final facultyImages = <int, File>{}.obs;
  final uploadedCentres = <Map<String, dynamic>>[].obs;
  final editingCentreId = Rxn<String>();
  StreamSubscription<List<Map<String, dynamic>>>? _centresSubscription;

  bool get isEditing => editingCentreId.value != null;

  @override
  void onInit() {
    super.onInit();
    _centresSubscription = _service.watchCentres().listen(
      uploadedCentres.assignAll,
      onError: (_) => _utils.toastMessage('Could not load uploaded centres.'),
    );
  }

  final isActive = true.obs;
  final isSaving = false.obs;

  static const classOptions = ['8th', '9th', '10th', '11th', '12th'];
  static const streamOptions = ['Science', 'Commerce'];
  static const subjectOptions = [
    'Science',
    'Physics',
    'Chemistry',
    'Mathematics',
    'Biology',
    'English',
    'Accountancy',
    'Business Studies',
    'Economics',
    'Social Science',
    'Computer Science',
  ];
  static const facilityOptions = [
    'AC Classrooms',
    'Library',
    'Doubt Sessions',
    'Regular Test Series',
    'Study Material',
    'Smart Board',
    'Small Batch Size',
    'Parent-Teacher Updates',
    'Revision Sessions',
    'Career Guidance',
  ];

  bool get needsStream => classes.any((c) => c == '11th' || c == '12th');

  void toggle(RxList<String> list, String value, bool selected) {
    if (selected) {
      if (!list.contains(value)) list.add(value);
    } else {
      list.remove(value);
    }
  }

  Future<File?> _pickCrop(int x, int y, String title) async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 95,
    );
    if (picked == null) return null;

    final cropped = await ImageCropper().cropImage(
      sourcePath: picked.path,
      aspectRatio: CropAspectRatio(ratioX: x.toDouble(), ratioY: y.toDouble()),
      compressQuality: 88,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: title,
          toolbarColor: const Color(0xFF704321),
          // Keep Android system icons in their own area above the crop toolbar.
          // Requires image_cropper 10.0.0 or newer (edge-to-edge uCrop support).
          statusBarLight: false,
          navBarLight: false,
          toolbarWidgetColor: Colors.white,
          activeControlsWidgetColor: const Color(0xFFB97943),
          lockAspectRatio: true,
        ),
        IOSUiSettings(title: title, aspectRatioLockEnabled: true),
      ],
    );
    return cropped == null ? null : File(cropped.path);
  }

  Future<void> pickCentreImage() async {
    try {
      final image = await _pickCrop(16, 9, 'Crop Centre Image');
      if (image != null) centreImage.value = image;
    } catch (_) {
      _utils.toastMessage('Could not select centre image.');
    }
  }

  Future<void> pickAdditionalCentreImages() async {
    final remaining =
        4 - centreGalleryImages.length - centreGalleryImageUrls.length;
    if (remaining <= 0) {
      _utils.toastMessage('You can add a maximum of 5 centre images in total.');
      return;
    }
    try {
      final pickedImages = await ImagePicker().pickMultiImage(imageQuality: 95);
      if (pickedImages.isEmpty) return;
      final selected = pickedImages.take(remaining).toList();
      if (pickedImages.length > remaining) {
        _utils.toastMessage(
          'Only $remaining additional photo(s) can be added.',
        );
      }
      for (final picked in selected) {
        final cropped = await ImageCropper().cropImage(
          sourcePath: picked.path,
          aspectRatio: const CropAspectRatio(ratioX: 16, ratioY: 9),
          compressQuality: 88,
          uiSettings: [
            AndroidUiSettings(
              toolbarTitle: 'Crop Centre Photo',
              toolbarColor: const Color(0xFF704321),
              // Keep Android system icons in their own area above the crop toolbar.
              // Requires image_cropper 10.0.0 or newer (edge-to-edge uCrop support).
              statusBarLight: false,
              navBarLight: false,
              toolbarWidgetColor: Colors.white,
              activeControlsWidgetColor: const Color(0xFFB97943),
              lockAspectRatio: true,
            ),
            IOSUiSettings(
              title: 'Crop Centre Photo',
              aspectRatioLockEnabled: true,
            ),
          ],
        );
        if (cropped != null) centreGalleryImages.add(File(cropped.path));
      }
    } catch (_) {
      _utils.toastMessage('Could not select additional centre images.');
    }
  }

  void removeAdditionalCentreImage(int index) {
    if (index >= 0 && index < centreGalleryImages.length) {
      centreGalleryImages.removeAt(index);
    } else {
      final urlIndex = index - centreGalleryImages.length;
      if (urlIndex >= 0 && urlIndex < centreGalleryImageUrls.length) {
        centreGalleryImageUrls.removeAt(urlIndex);
      }
    }
  }

  Future<void> pickFacultyImage(int index) async {
    try {
      final image = await _pickCrop(3, 4, 'Crop Faculty Portrait');
      if (image != null) facultyImages[index] = image;
    } catch (_) {
      _utils.toastMessage('Could not select faculty image.');
    }
  }

  void addBatch() => batches.add(CentreBatchDraft());

  void removeBatch(int index) {
    if (index < 0 || index >= batches.length) return;
    final batch = batches.removeAt(index);
    batch.dispose();
  }

  void addFaculty() => faculty.add(FacultyDraft());

  void removeFaculty(int index) {
    if (index < 0 || index >= faculty.length) return;
    final removed = faculty.removeAt(index);
    removed.dispose();

    // Re-key images after removal so each portrait remains attached to its teacher.
    final shifted = <int, File>{};
    for (final entry in facultyImages.entries) {
      if (entry.key < index) shifted[entry.key] = entry.value;
      if (entry.key > index) shifted[entry.key - 1] = entry.value;
    }
    facultyImages.assignAll(shifted);
  }

  void editCentre(Map<String, dynamic> data) {
    editingCentreId.value = data['id']?.toString();
    name.text = (data['name'] ?? '').toString();
    area.text = (data['area'] ?? '').toString();
    address.text = (data['address'] ?? '').toString();
    phone.text = (data['phone'] ?? '').toString();
    email.text = (data['email'] ?? '').toString();
    website.text = (data['website'] ?? '').toString();
    description.text = (data['description'] ?? '').toString();
    openingHours.text = (data['openingHours'] ?? '').toString();
    latitude.text = data['latitude']?.toString() ?? '';
    longitude.text = data['longitude']?.toString() ?? '';
    centreImage.value = null;
    centreImageUrl.value = data['coverImageUrl']?.toString();
    centreGalleryImages.clear();
    final savedImageUrls = List<String>.from(
      data['imageUrls'] ?? const <String>[],
    );
    centreGalleryImageUrls.assignAll(
      savedImageUrls.where(
            (url) => url.isNotEmpty && url != centreImageUrl.value,
      ),
    );

    classes.assignAll(List<String>.from(data['classes'] ?? const []));
    streams.assignAll(List<String>.from(data['streams'] ?? const []));
    subjects.assignAll(List<String>.from(data['subjects'] ?? const []));
    facilities.assignAll(List<String>.from(data['facilities'] ?? const []));
    isActive.value = data['isActive'] == true;

    for (final member in faculty) {
      member.dispose();
    }
    faculty.clear();
    facultyImages.clear();
    final savedFaculty = (data['faculty'] as List?) ?? const [];
    for (final raw in savedFaculty) {
      final item = Map<String, dynamic>.from(raw as Map);
      final f = FacultyDraft();
      f.name.text = (item['name'] ?? '').toString();
      f.qualification.text = (item['qualification'] ?? '').toString();
      f.designation.text = (item['designation'] ?? '').toString();
      f.experienceYears.text = (item['experienceYears'] ?? '').toString();
      f.bio.text = (item['bio'] ?? '').toString();
      f.subjects.assignAll(List<String>.from(item['subjects'] ?? const []));
      f.imageUrl = (item['imageUrl'] ?? '').toString();
      faculty.add(f);
    }

    for (final batch in batches) {
      batch.dispose();
    }
    batches.clear();
    final savedBatches = (data['batches'] as List?) ?? const [];
    for (final raw in savedBatches) {
      final item = Map<String, dynamic>.from(raw as Map);
      final b = CentreBatchDraft();
      b.name.text = (item['name'] ?? '').toString();
      b.classes.assignAll(List<String>.from(item['classes'] ?? const []));
      b.streams.assignAll(List<String>.from(item['streams'] ?? const []));
      b.subjects.assignAll(List<String>.from(item['subjects'] ?? const []));
      b.timing.text = (item['timing'] ?? '').toString();
      b.days.text = (item['days'] ?? '').toString();
      b.classesPerWeek.text = (item['classesPerWeek'] ?? '').toString();
      b.monthlyFee.text = (item['monthlyFee'] ?? '').toString();
      b.notes.text = (item['notes'] ?? '').toString();
      batches.add(b);
    }
    _utils.toastMessage('Centre loaded. Edit the details and save changes.');
  }

  void cancelEdit() {
    editingCentreId.value = null;
    centreImage.value = null;
    centreImageUrl.value = null;
    centreGalleryImages.clear();
    centreGalleryImageUrls.clear();
    name.clear();
    area.clear();
    address.clear();
    phone.clear();
    email.clear();
    website.clear();
    description.clear();
    openingHours.clear();
    latitude.clear();
    longitude.clear();
    classes.clear();
    streams.clear();
    subjects.clear();
    facilities.clear();
    isActive.value = true;
    for (final f in faculty) {
      f.dispose();
    }
    faculty.clear();
    facultyImages.clear();
    for (final b in batches) {
      b.dispose();
    }
    batches.clear();
    formKey.currentState?.reset();
  }

  Future<void> saveCentre() async {
    if (isSaving.value) return;
    final valid = formKey.currentState?.validate() ?? false;
    if (!valid) {
      _utils.toastMessage('Please complete all required fields.');
      return;
    }
    if (centreImage.value == null &&
        (centreImageUrl.value == null || centreImageUrl.value!.isEmpty)) {
      _utils.toastMessage('Please add a centre cover image.');
      return;
    }
    if (centreGalleryImages.length + centreGalleryImageUrls.length < 2) {
      _utils.toastMessage(
        'Add at least two additional centre photos (3 images total including the cover).',
      );
      return;
    }
    if (centreGalleryImages.length + centreGalleryImageUrls.length > 4) {
      _utils.toastMessage(
        'A maximum of 5 centre images are allowed including the cover.',
      );
      return;
    }
    if (classes.isEmpty) {
      _utils.toastMessage('Select at least one class.');
      return;
    }
    if (needsStream && streams.isEmpty) {
      _utils.toastMessage('Select a stream for 11th/12th classes.');
      return;
    }
    if (subjects.isEmpty) {
      _utils.toastMessage('Select at least one subject.');
      return;
    }
    if (facilities.isEmpty) {
      _utils.toastMessage('Select at least one facility.');
      return;
    }
    if (faculty.isEmpty) {
      _utils.toastMessage('Add at least one faculty member.');
      return;
    }
    for (var i = 0; i < faculty.length; i++) {
      final f = faculty[i];
      if (f.name.text.trim().isEmpty ||
          f.qualification.text.trim().isEmpty ||
          f.designation.text.trim().isEmpty ||
          f.experienceYears.text.trim().isEmpty ||
          int.tryParse(f.experienceYears.text.trim()) == null ||
          f.bio.text.trim().isEmpty ||
          f.subjects.isEmpty ||
          (facultyImages[i] == null && f.imageUrl.isEmpty)) {
        _utils.toastMessage(
          'Complete all details and portrait for Faculty ${i + 1}.',
        );
        return;
      }
    }
    if (batches.isEmpty) {
      _utils.toastMessage('Add at least one batch.');
      return;
    }
    for (var i = 0; i < batches.length; i++) {
      final b = batches[i];
      if (b.name.text.trim().isEmpty ||
          b.classes.isEmpty ||
          b.subjects.isEmpty ||
          b.timing.text.trim().isEmpty ||
          b.days.text.trim().isEmpty ||
          int.tryParse(b.classesPerWeek.text.trim()) == null ||
          double.tryParse(b.monthlyFee.text.trim()) == null ||
          b.notes.text.trim().isEmpty) {
        _utils.toastMessage(
          'Complete all required details for Batch ${i + 1}.',
        );
        return;
      }
      if (b.classes.any((x) => x == '11th' || x == '12th') &&
          b.streams.isEmpty) {
        _utils.toastMessage('Select a stream for Batch ${i + 1}.');
        return;
      }
    }

    isSaving.value = true;
    try {
      final id =
          editingCentreId.value ??
              DateTime.now().microsecondsSinceEpoch.toString();
      final coverUrl = centreImage.value != null
          ? await _service.uploadImage(centreImage.value!, id, 'cover')
          : centreImageUrl.value!;
      final imageUrls = <String>[coverUrl, ...centreGalleryImageUrls];
      for (final image in centreGalleryImages) {
        imageUrls.add(await _service.uploadImage(image, id, 'gallery'));
      }
      final facultyData = <Map<String, dynamic>>[];
      for (var i = 0; i < faculty.length; i++) {
        final f = faculty[i];
        final picked = facultyImages[i];
        final imageUrl = picked != null
            ? await _service.uploadImage(picked, id, 'faculty')
            : f.imageUrl;
        facultyData.add(f.toMap(imageUrl));
      }
      final data = <String, dynamic>{
        'name': name.text.trim(),
        'area': area.text.trim(),
        'address': address.text.trim(),
        'phone': phone.text.trim(),
        'email': email.text.trim(),
        'website': website.text.trim(),
        'description': description.text.trim(),
        'openingHours': openingHours.text.trim(),
        'latitude': double.tryParse(latitude.text.trim()),
        'longitude': double.tryParse(longitude.text.trim()),
        'coverImageUrl': coverUrl,
        'imageUrls': imageUrls,
        'classes': classes.toList(),
        'streams': needsStream ? streams.toList() : <String>[],
        'subjects': subjects.toList(),
        'facilities': facilities.toList(),
        'faculty': facultyData,
        'batches': batches.map((b) => b.toMap()).toList(),
        'isActive': isActive.value,
        'schemaVersion': 1,
      };
      if (isEditing) {
        await _service.updateCentre(id, data);
        _utils.toastMessage('Offline centre updated successfully.');
      } else {
        await _service.createCentre(id, data);
        _utils.toastMessage('Offline centre uploaded successfully.');
      }
      cancelEdit();
    } catch (e) {
      _utils.toastMessage(
        'Could not save centre. Check Storage rules, Firestore rules and connection.',
      );
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    _centresSubscription?.cancel();
    for (final controller in [
      name,
      area,
      address,
      phone,
      email,
      website,
      description,
      openingHours,
      latitude,
      longitude,
    ]) {
      controller.dispose();
    }
    for (final member in faculty) {
      member.dispose();
    }
    for (final batch in batches) {
      batch.dispose();
    }
    super.onClose();
  }
}

