
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UniversalNotificationController extends GetxController {
  final FirebaseFunctions _functions =
  FirebaseFunctions.instanceFor(region: 'asia-south1');

  final titleController = TextEditingController();
  final messageController = TextEditingController();

  final isSending = false.obs;

  // Reactive values for live notification preview.
  final titlePreview = ''.obs;
  final messagePreview = ''.obs;

  // Notification type selection.
  // false = Universal Notification
  // true = Profile Completion Notification
  final isProfileCompletionNotification = false.obs;

  void selectNotificationType(bool isProfileCompletion) {
    isProfileCompletionNotification.value = isProfileCompletion;
  }

  @override
  void onInit() {
    super.onInit();

    titleController.addListener(() {
      titlePreview.value = titleController.text;
    });

    messageController.addListener(() {
      messagePreview.value = messageController.text;
    });
  }

  // Existing Universal and Profile Completion notification method.
  // Existing logic is preserved.
  Future<void> sendNotification() async {
    final title = titleController.text.trim();
    final message = messageController.text.trim();

    if (title.isEmpty) {
      Get.snackbar(
        'Missing Title',
        'Please enter a notification title.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (title.length > 60) {
      Get.snackbar(
        'Invalid Title',
        'Title cannot exceed 60 characters.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (message.isEmpty) {
      Get.snackbar(
        'Missing Message',
        'Please enter a notification message.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (message.length > 250) {
      Get.snackbar(
        'Invalid Message',
        'Message cannot exceed 250 characters.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (isSending.value) return;

    try {
      isSending.value = true;

      final functionName = isProfileCompletionNotification.value
          ? 'sendProfileCompletionNotification'
          : 'sendUniversalNotification';

      final callable = _functions.httpsCallable(functionName);

      final result = await callable.call({
        'title': title,
        'message': message,
      });

      final data = Map<String, dynamic>.from(result.data);

      if (data['success'] == true) {
        titleController.clear();
        messageController.clear();

        if (isProfileCompletionNotification.value) {
          final eligibleStudents = data['eligibleStudents'] ?? 0;
          final recipients = data['recipients'] ?? 0;

          Get.snackbar(
            'Profile Notification Processed',
            'Eligible students: $eligibleStudents | Push recipients: $recipients',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green.shade700,
            colorText: Colors.white,
            duration: const Duration(seconds: 4),
          );

          debugPrint('Eligible students: $eligibleStudents');
          debugPrint('Recipients: $recipients');
          debugPrint('Notification IDs: ${data['notificationIds']}');
        } else {
          Get.snackbar(
            'Notification Sent',
            'Your notification request was accepted successfully.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green.shade700,
            colorText: Colors.white,
          );

          debugPrint('Notification ID: ${data['notificationId']}');
          debugPrint('Recipients: ${data['recipients']}');
        }
      } else {
        Get.snackbar(
          'Notification Failed',
          'The notification could not be sent.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } on FirebaseFunctionsException catch (e) {
      debugPrint(
        'Firebase Functions Error: ${e.code} - ${e.message}',
      );

      Get.snackbar(
        'Sending Failed',
        e.message ?? 'Unable to send notification.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      debugPrint('Notification Error: $e');

      Get.snackbar(
        'Error',
        'Something went wrong. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSending.value = false;
    }
  }

  // NEW: Send academic notification to matching students only.

  Future<void> sendAcademicNotification({
    required String className,
    String? stream,
    required Map<String, dynamic> materialData,
  }) async {
    if (isSending.value) return;

    final title = titleController.text.trim();
    final message = messageController.text.trim();

    if (title.isEmpty || title.length > 60) {
      Get.snackbar(
        'Invalid Title',
        'Title must contain between 1 and 60 characters.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (message.isEmpty || message.length > 250) {
      Get.snackbar(
        'Invalid Message',
        'Message must contain between 1 and 250 characters.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final String materialType =
    (materialData['materialType'] ?? '').toString();

    const Map<String, String> destinationMap = {
      'videos': 'videos',
      'pyq': 'pyq',
      'test_series': 'tests',
    };

    final String? destination = destinationMap[materialType];

    if (destination == null) {
      Get.snackbar(
        'Unsupported Material',
        'Notifications are not supported for this material type.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isSending.value = true;

    try {
      final callable =
      _functions.httpsCallable('sendAcademicNotification');

      final result = await callable.call({
        'title': title,
        'message': message,
        'className': className,
        'stream': stream,

        // Navigation payload
        'destination': destination,
        'materialType': materialType,
        'materialScope': materialData['materialScope'],
        'subjectTitle': materialData['subjectTitle'],
        'chapterTitle': materialData['chapterTitle'],
        'topicTitle': materialData['topicTitle'],
      });

      final data = Map<String, dynamic>.from(result.data);

      if (data['success'] == true) {
        titleController.clear();
        messageController.clear();

        final eligibleStudents = data['eligibleStudents'] ?? 0;
        final recipients = data['recipients'] ?? 0;

        debugPrint('Academic notification successful.');
        debugPrint('Destination: $destination');
        debugPrint('Material type: $materialType');
        debugPrint('Material scope: ${materialData['materialScope']}');
        debugPrint('Target class: ${data['targetClass']}');
        debugPrint('Target stream: ${data['targetStream']}');
        debugPrint('Eligible students: $eligibleStudents');
        debugPrint('Push recipients: $recipients');
        debugPrint('Notification IDs: ${data['notificationIds']}');

        Get.snackbar(
          'Academic Notification Processed',
          'Eligible students: $eligibleStudents | Push recipients: $recipients',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
        );
      } else {
        Get.snackbar(
          'Notification Failed',
          'The academic notification could not be sent.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } on FirebaseFunctionsException catch (e) {
      debugPrint(
        'Academic Notification Error: ${e.code} - ${e.message}',
      );

      Get.snackbar(
        'Sending Failed',
        e.message ?? 'Unable to send academic notification.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      debugPrint('Academic Notification Error: $e');

      Get.snackbar(
        'Error',
        'Something went wrong. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSending.value = false;
    }
  }

  @override
  void onClose() {
    titleController.dispose();
    messageController.dispose();
    super.onClose();
  }
}
