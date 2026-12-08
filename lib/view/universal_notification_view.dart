
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/universal_notification_controller.dart';

class UniversalNotificationView extends StatelessWidget {
  UniversalNotificationView({super.key});

  final UniversalNotificationController controller =
  Get.put(UniversalNotificationController());

  static const Color navy = Color(0xFF17243B);
  static const Color gold = Color(0xFFC69B52);
  static const Color background = Color(0xFFFFF9F2);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Notifications',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header card
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF17243B),
                      Color(0xFF293D5C),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.notifications_active_outlined,
                      color: gold,
                      size: 32.sp,
                    ),
                    SizedBox(height: 14.h),
                    Text(
                      'Reach Your Students',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 7.h),
                    Text(
                      'Send important updates and announcements '
                          'to your PKC students.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13.sp,
                        height: 1.5,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 7.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      child: Obx(
                            () => Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              controller.isProfileCompletionNotification.value
                                  ? Icons.person_outline
                                  : Icons.groups_outlined,
                              color: gold,
                              size: 17.sp,
                            ),
                            SizedBox(width: 7.w),
                            Text(
                              controller.isProfileCompletionNotification.value
                                  ? 'Incomplete Profiles'
                                  : 'All Subscribed Users',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 26.h),

              // Notification type selector
              _fieldLabel('Notification Type'),

              SizedBox(height: 10.h),

              Obx(
                    () => Container(
                  padding: EdgeInsets.all(5.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(13.r),
                    border: Border.all(
                      color: gold.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _notificationTypeButton(
                          label: 'Universal',
                          icon: Icons.groups_outlined,
                          selected: !controller
                              .isProfileCompletionNotification.value,
                          onTap: () {
                            controller.selectNotificationType(false);
                          },
                        ),
                      ),
                      Expanded(
                        child: _notificationTypeButton(
                          label: 'Profile Completion',
                          icon: Icons.person_outline,
                          selected: controller
                              .isProfileCompletionNotification.value,
                          onTap: () {
                            controller.selectNotificationType(true);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 26.h),

              // Compose section
              Text(
                'Compose Notification',
                style: TextStyle(
                  color: navy,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 6.h),

              Text(
                'Write a clear and engaging announcement.',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12.sp,
                ),
              ),

              SizedBox(height: 20.h),

              _fieldLabel('Notification Title'),

              SizedBox(height: 8.h),

              TextField(
                controller: controller.titleController,
                maxLength: 60,
                textCapitalization: TextCapitalization.sentences,
                decoration: _inputDecoration(
                  hint: 'e.g. New Study Material Available',
                  icon: Icons.title_rounded,
                ),
              ),

              SizedBox(height: 18.h),

              _fieldLabel('Notification Message'),

              SizedBox(height: 8.h),

              TextField(
                controller: controller.messageController,
                maxLength: 250,
                maxLines: 4,
                minLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: _inputDecoration(
                  hint: 'Write your notification message here...',
                  icon: Icons.message_outlined,
                ),
              ),

              SizedBox(height: 18.h),

              // Notification preview
              _fieldLabel('Notification Preview'),

              SizedBox(height: 10.h),

              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15.r),
                  border: Border.all(
                    color: gold.withValues(alpha: 0.5),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 42.w,
                      width: 42.w,
                      decoration: BoxDecoration(
                        color: navy,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.school_rounded,
                        color: gold,
                        size: 23.sp,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pramod Kumar Classes',
                            style: TextStyle(
                              color: navy,
                              fontWeight: FontWeight.bold,
                              fontSize: 12.sp,
                            ),
                          ),
                          SizedBox(height: 6.h),

                          // Live title preview
                          Obx(() {
                            final title =
                            controller.titlePreview.value.trim();

                            return Text(
                              title.isEmpty
                                  ? 'Notification title'
                                  : title,
                              style: TextStyle(
                                color: Colors.black87,
                                fontWeight: FontWeight.w700,
                                fontSize: 14.sp,
                              ),
                            );
                          }),

                          SizedBox(height: 4.h),

                          // Live message preview
                          Obx(() {
                            final message =
                            controller.messagePreview.value.trim();

                            return Text(
                              message.isEmpty
                                  ? 'Your notification message will appear here.'
                                  : message,
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 12.sp,
                                height: 1.4,
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 25.h),

              // Information notice
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0D8),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.brown.shade700,
                      size: 19.sp,
                    ),
                    SizedBox(width: 9.w),
                    Expanded(
                      child: Obx(
                            () => Text(
                          controller.isProfileCompletionNotification.value
                              ? 'This notification targets students whose '
                              'required profile fields are incomplete.'
                              : 'This notification will be sent to all '
                              'users subscribed to your PKC OneSignal app.',
                          style: TextStyle(
                            color: Colors.brown.shade800,
                            fontSize: 11.sp,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 22.h),

              // Send button
              Obx(
                    () => SizedBox(
                  width: double.infinity,
                  height: 52.h,
                  child: ElevatedButton(
                    onPressed: controller.isSending.value
                        ? null
                        : controller.sendNotification,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: navy,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade400,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13.r),
                      ),
                      elevation: 0,
                    ),
                    child: controller.isSending.value
                        ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.send_rounded,
                          color: gold,
                          size: 19.sp,
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          'Send Notification',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(height: 25.h),
            ],
          ),
        ),
      ),
    );
  }

  // Notification type selector button
  Widget _notificationTypeButton({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(
          horizontal: 8.w,
          vertical: 13.h,
        ),
        decoration: BoxDecoration(
          color: selected ? navy : Colors.transparent,
          borderRadius: BorderRadius.circular(11.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16.sp,
              color: selected ? gold : navy,
            ),
            SizedBox(width: 5.w),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? Colors.white : navy,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        color: navy,
        fontSize: 13.sp,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(
        icon,
        color: gold,
        size: 20.sp,
      ),
      hintStyle: TextStyle(
        color: Colors.grey.shade400,
        fontSize: 12.sp,
      ),
      filled: true,
      fillColor: Colors.white,
      counterStyle: TextStyle(
        fontSize: 10.sp,
        color: Colors.grey.shade500,
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: 14.w,
        vertical: 15.h,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(
          color: Colors.grey.shade200,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(
          color: Colors.grey.shade200,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(
          color: gold,
          width: 1.4,
        ),
      ),
    );
  }
}
