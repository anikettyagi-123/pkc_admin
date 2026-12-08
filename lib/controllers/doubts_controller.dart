import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../firebase/doubts_firebase.dart';



class DoubtsController extends GetxController {
  final DoubtsFirebase _firebase = DoubtsFirebase();
  final ImagePicker _imagePicker = ImagePicker();

  final RxList<Map<String, dynamic>> doubts = <Map<String, dynamic>>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isSendingReply = false.obs;
  final Rxn<File> selectedReplyImage = Rxn<File>();
  final RxString selectedFilter = 'All'.obs;

  final TextEditingController replyController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    _listenToDoubts();
  }

  void _listenToDoubts() {
    _firebase.watchAllDoubts().listen(
          (snapshot) {
        doubts.assignAll(snapshot.docs.map((doc) {
          return {
            ...doc.data(),
            'documentId': doc.id,
          };
        }).toList());
        isLoading.value = false;
      },
      onError: (error) {
        isLoading.value = false;
        Get.snackbar('Error', 'Unable to load doubts: $error');
      },
    );
  }

  List<Map<String, dynamic>> get filteredDoubts {
    if (selectedFilter.value == 'All') return doubts.toList();

    if (selectedFilter.value == 'Pending') {
      return doubts.where((doubt) {
        final status = (doubt['status'] ?? 'pending')
            .toString()
            .toLowerCase();
        return status != 'solved' &&
            status != 'resolved' &&
            status != 'answered' &&
            status != 'replied';
      }).toList();
    }

    return doubts.where((doubt) {
      final status = (doubt['status'] ?? '').toString().toLowerCase();
      return status == 'solved' ||
          status == 'resolved' ||
          status == 'answered' ||
          status == 'replied';
    }).toList();
  }

  bool isSolved(Map<String, dynamic> doubt) {
    final status = (doubt['status'] ?? '').toString().toLowerCase();
    return status == 'solved' ||
        status == 'resolved' ||
        status == 'answered' ||
        status == 'replied';
  }

  Future<void> pickReplyImage() async {
    try {
      final XFile? picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (picked != null) selectedReplyImage.value = File(picked.path);
    } catch (error) {
      Get.snackbar('Image error', 'Could not select image: $error');
    }
  }

  void removeReplyImage() {
    selectedReplyImage.value = null;
  }

  Future<void> sendReply(Map<String, dynamic> doubt) async {
    final doubtId = (doubt['documentId'] ?? '').toString();
    final replyText = replyController.text.trim();
    final image = selectedReplyImage.value;

    if (doubtId.isEmpty) {
      Get.snackbar('Error', 'Doubt ID is missing.');
      return;
    }

    if (replyText.isEmpty && image == null) {
      Get.snackbar('Reply required', 'Enter an answer or attach an image.');
      return;
    }

    isSendingReply.value = true;
    try {
      String? imageUrl;
      String? imagePath;

      if (image != null) {
        final uploaded = await _firebase.uploadReplyImage(
          doubtId: doubtId,
          image: image,
        );
        imageUrl = uploaded['url'];
        imagePath = uploaded['path'];
      }

      await _firebase.saveReply(
        doubtId: doubtId,
        replyText: replyText,
        replyImageUrl: imageUrl,
        replyImagePath: imagePath,
      );

      replyController.clear();
      selectedReplyImage.value = null;
      Get.back();
      Get.snackbar('Reply sent', 'Your answer has been saved successfully.');
    } catch (error) {
      Get.snackbar('Reply failed', error.toString());
    } finally {
      isSendingReply.value = false;
    }
  }

  @override
  void onClose() {
    replyController.dispose();
    super.onClose();
  }
}
