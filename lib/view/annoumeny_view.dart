import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/announcement_controller.dart';


/// Standalone announcement manager screen for the PKC admin app.
class AnnouncementView extends StatelessWidget {
  AnnouncementView({super.key});

  static const Color _bg = Color(0xFFF8F5F0);
  static const Color _ink = Color(0xFF30251E);
  static const Color _brown = Color(0xFF704321);
  static const Color _muted = Color(0xFF87796D);
  static const Color _border = Color(0xFFE9DED2);
  static const Color _gold = Color(0xFFC49A5A);

  final AnnouncementController controller =
  Get.put(AnnouncementController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        foregroundColor: _ink,
        title: Text(
          'Announcement Manager',
          style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Obx(
              () => SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 30.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _introCard(),
                SizedBox(height: 18.h),
                _heading(
                  controller.isEditing
                      ? 'Edit announcement'
                      : 'Create announcement',
                  'Add a 16:9 banner, title and short description',
                ),
                SizedBox(height: 12.h),
                _formCard(),
                SizedBox(height: 22.h),
                _heading(
                  'Saved announcements',
                  'Manage the active announcement and display order',
                ),
                SizedBox(height: 10.h),
                _announcementList(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _introCard() => Container(
    width: double.infinity,
    padding: EdgeInsets.all(17.w),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF79502F), Color(0xFF4D3020)],
      ),
      borderRadius: BorderRadius.circular(22.r),
      boxShadow: [
        BoxShadow(
          color: _brown.withValues(alpha: .15),
          blurRadius: 18,
          offset: const Offset(0, 7),
        ),
      ],
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PKC ANNOUNCEMENTS',
                style: TextStyle(
                  color: const Color(0xFFF3D9B9),
                  fontSize: 10.sp,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Share important\nupdates with students.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20.sp,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 7.h),
              Text(
                'Publish a banner with a title and description.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .78),
                  fontSize: 11.sp,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 10.w),
        Icon(
          Icons.campaign_rounded,
          size: 46.sp,
          color: const Color(0xFFF3D9B9),
        ),
      ],
    ),
  );

  Widget _heading(String title, String subtitle) => Row(
    children: [
      Container(
        width: 4.w,
        height: 29.h,
        decoration: BoxDecoration(
          color: _gold,
          borderRadius: BorderRadius.circular(5.r),
        ),
      ),
      SizedBox(width: 9.w),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w800,
                color: _ink,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              subtitle,
              style: TextStyle(fontSize: 10.5.sp, color: _muted),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _formCard() => _surface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                controller.isEditing
                    ? 'EDIT ANNOUNCEMENT'
                    : 'NEW ANNOUNCEMENT',
                style: TextStyle(
                  fontSize: 11.sp,
                  letterSpacing: .8,
                  fontWeight: FontWeight.w800,
                  color: _brown,
                ),
              ),
            ),
            if (controller.isEditing)
              TextButton.icon(
                onPressed: controller.clearForm,
                icon: const Icon(Icons.close_rounded, size: 16),
                label: const Text('Cancel edit'),
              ),
          ],
        ),
        SizedBox(height: 10.h),
        _label('BANNER IMAGE (16:9)'),
        SizedBox(height: 7.h),
        _bannerPicker(),
        SizedBox(height: 14.h),
        _label('ANNOUNCEMENT TITLE'),
        SizedBox(height: 6.h),
        TextField(
          controller: controller.titleController,
          textCapitalization: TextCapitalization.sentences,
          decoration: _input('e.g. Admissions Open 2027'),
        ),
        SizedBox(height: 13.h),
        _label('ANNOUNCEMENT DESCRIPTION'),
        SizedBox(height: 6.h),
        TextField(
          controller: controller.descriptionController,
          minLines: 2,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: _input('Write a short announcement for students'),
        ),
        SizedBox(height: 13.h),
        _label('QUEUE ORDER'),
        SizedBox(height: 6.h),
        TextField(
          controller: controller.orderController,
          keyboardType: TextInputType.number,
          decoration: _input('1 = first in carousel'),
        ),
        SizedBox(height: 8.h),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          activeColor: _brown,
          value: controller.isActive.value,
          onChanged: (value) => controller.isActive.value = value,
          title: Text(
            'Publish announcement',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
          ),
          subtitle: Text(
            'Only one announcement can be active at a time.',
            style: TextStyle(fontSize: 10.sp, color: _muted),
          ),
        ),
        SizedBox(height: 8.h),
        SizedBox(
          width: double.infinity,
          height: 48.h,
          child: ElevatedButton.icon(
            onPressed: controller.isSaving.value
                ? null
                : controller.saveAnnouncement,
            style: ElevatedButton.styleFrom(
              backgroundColor: _brown,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13.r),
              ),
            ),
            icon: controller.isSaving.value
                ? SizedBox(
              width: 17.w,
              height: 17.w,
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
                : const Icon(Icons.cloud_upload_rounded, size: 19),
            label: Text(
              controller.isEditing
                  ? 'Save changes'
                  : 'Publish announcement',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _bannerPicker() => InkWell(
    onTap: controller.isPickingImage.value
        ? null
        : controller.pickBanner,
    borderRadius: BorderRadius.circular(14.r),
    child: Container(
      width: double.infinity,
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF8),
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        children: [
          if (controller.selectedBanner.value != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: Image.file(
                controller.selectedBanner.value!,
                width: double.infinity,
                height: 160.h,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                const Icon(Icons.broken_image_outlined),
              ),
            )
          else if ((controller.editingImageUrl.value ?? '').isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: Image.network(
                controller.editingImageUrl.value!,
                width: double.infinity,
                height: 160.h,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                const Icon(Icons.broken_image_outlined),
              ),
            )
          else
            Container(
              width: double.infinity,
              height: 150.h,
              decoration: BoxDecoration(
                color: const Color(0xFFF6F0E7),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                Icons.add_photo_alternate_outlined,
                color: _brown,
                size: 38.sp,
              ),
            ),
          SizedBox(height: 9.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.photo_library_outlined,
                size: 16.sp,
                color: _brown,
              ),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  controller.isPickingImage.value
                      ? 'Opening gallery…'
                      : controller.selectedBannerName.value.isNotEmpty
                      ? controller.selectedBannerName.value
                      : 'Choose and crop 16:9 banner',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    color: _brown,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _announcementList() {
    if (controller.isLoading.value) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(color: _brown),
        ),
      );
    }

    if (controller.announcements.isEmpty) {
      return _surface(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 22.h),
            child: Column(
              children: [
                Icon(
                  Icons.campaign_outlined,
                  size: 34.sp,
                  color: _muted,
                ),
                SizedBox(height: 8.h),
                Text(
                  'No announcements yet',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  'Create your first announcement above.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10.sp, color: _muted),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: controller.announcements.map(_announcementTile).toList(),
    );
  }

  Widget _announcementTile(Map<String, dynamic> item) {
    final active = item['isActive'] != false;
    final title = (item['title'] ?? '').toString();
    final imageUrl = (item['imageUrl'] ?? '').toString();
    final order = (item['order'] ?? '-').toString();

    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(11.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: Image.network(
                imageUrl,
                width: double.infinity,
                height: 130.h,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 100.h,
                  color: const Color(0xFFF2E9DF),
                  child: const Center(
                    child: Icon(Icons.broken_image_outlined),
                  ),
                ),
              ),
            ),
          SizedBox(height: 9.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      'Queue: $order  •  ${active ? 'Active' : 'Inactive'}',
                      style: TextStyle(fontSize: 9.5.sp, color: _muted),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') controller.editAnnouncement(item);
                  if (value == 'delete') _confirmDelete(item);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
              Switch.adaptive(
                value: active,
                activeColor: _brown,
                onChanged: (value) =>
                    controller.toggleAnnouncement(item, value),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmDelete(Map<String, dynamic> item) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete announcement?'),
        content: const Text(
          'This will remove the announcement and its banner from Firebase Storage.',
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteAnnouncement(item);
            },
            child: Text(
              'Delete',
              style: TextStyle(color: Colors.red.shade700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _surface({required Widget child}) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(15.w),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18.r),
      border: Border.all(color: _border),
      boxShadow: [
        BoxShadow(
          color: _brown.withValues(alpha: .035),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: child,
  );

  Widget _label(String value) => Text(
    value,
    style: TextStyle(
      fontSize: 9.5.sp,
      letterSpacing: .65,
      fontWeight: FontWeight.w800,
      color: _muted,
    ),
  );

  InputDecoration _input(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(
      fontSize: 11.sp,
      color: const Color(0xFFB0A397),
    ),
    filled: true,
    fillColor: const Color(0xFFFFFCF8),
    contentPadding: EdgeInsets.symmetric(
      horizontal: 12.w,
      vertical: 12.h,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: const BorderSide(color: _border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: const BorderSide(color: _border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: const BorderSide(color: _brown, width: 1.3),
    ),
  );
}
