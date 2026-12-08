import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/review_controller.dart';


/// Standalone PKC Student Reviews admin screen.
/// It is intentionally not connected to the admin home screen.
class StudentReviewView extends StatelessWidget {
  StudentReviewView({super.key});

  static const Color _bg = Color(0xFFF8F5F0);
  static const Color _ink = Color(0xFF30251E);
  static const Color _brown = Color(0xFF704321);
  static const Color _muted = Color(0xFF87796D);
  static const Color _border = Color(0xFFE9DED2);
  static const Color _gold = Color(0xFFC49A5A);

  final StudentReviewController controller =
  Get.put(StudentReviewController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        foregroundColor: _ink,
        title: Text('Student Reviews',
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(
        top: false,
        child: Obx(() => SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 30.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _introCard(),
              SizedBox(height: 18.h),
              _heading('1. Select class', 'Each class has its own review row'),
              SizedBox(height: 9.h),
              _classSelector(),
              if (controller.needsStream) ...[
                SizedBox(height: 12.h),
                _streamSelector(),
              ],
              if (!controller.needsStream ||
                  controller.selectedStream.value != null) ...[
                SizedBox(height: 20.h),
                _heading(
                  controller.editingReviewId.value == null
                      ? '2. Add student review'
                      : '2. Edit student review',
                  '${controller.reviews.length}/3 students in this row',
                ),
                SizedBox(height: 9.h),
                _formCard(),
                SizedBox(height: 22.h),
                _heading('Saved student reviews',
                    'Manage order and visibility in the student app'),
                SizedBox(height: 9.h),
                _savedReviews(),
              ],
            ],
          ),
        )),
      ),
    );
  }

  Widget _introCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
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
                Text('PKC • STUDENT STORIES',
                    style: TextStyle(
                        color: const Color(0xFFF3D9B9),
                        fontSize: 9.sp,
                        letterSpacing: 1.3,
                        fontWeight: FontWeight.w800)),
                SizedBox(height: 8.h),
                Text('Voices that inspire.',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 21.sp,
                        fontWeight: FontWeight.w800)),
                SizedBox(height: 5.h),
                Text('Add genuine student experiences, one class at a time.',
                    style: TextStyle(
                        color: const Color(0xFFF4E8DC),
                        fontSize: 11.sp,
                        height: 1.4)),
              ],
            ),
          ),
          Container(
            width: 54.w,
            height: 54.w,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(17.r),
              border: Border.all(color: const Color(0x66E5C58D)),
            ),
            child: Icon(Icons.school_rounded,
                color: const Color(0xFFF0D29D), size: 29.sp),
          ),
        ],
      ),
    );
  }

  Widget _heading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: TextStyle(
                color: _ink, fontSize: 14.sp, fontWeight: FontWeight.w800)),
        SizedBox(height: 3.h),
        Text(subtitle,
            style: TextStyle(color: _muted, fontSize: 10.sp)),
      ],
    );
  }

  Widget _classSelector() {
    return Container(
      padding: EdgeInsets.all(13.w),
      decoration: _cardDecoration(),
      child: Wrap(
        spacing: 8.w,
        runSpacing: 8.h,
        children: StudentReviewController.classOptions.map((value) {
          final bool selected = controller.selectedClass.value == value;
          return ChoiceChip(
            label: Text(value),
            selected: selected,
            onSelected: (_) => controller.selectClass(value),
            selectedColor: _brown,
            backgroundColor: const Color(0xFFF4EEE7),
            labelStyle: TextStyle(
              color: selected ? Colors.white : _ink,
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
            ),
            side: BorderSide(
                color: selected ? _brown : _border, width: 1),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11.r)),
          );
        }).toList(),
      ),
    );
  }

  Widget _streamSelector() {
    return Container(
      padding: EdgeInsets.all(13.w),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Choose stream',
              style: TextStyle(
                  color: _ink, fontSize: 12.sp, fontWeight: FontWeight.w800)),
          SizedBox(height: 9.h),
          Row(
            children: StudentReviewController.streamOptions.map((stream) {
              final bool selected = controller.selectedStream.value == stream;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: 7.w),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12.r),
                    onTap: () => controller.selectStream(stream),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      decoration: BoxDecoration(
                        color: selected ? _brown : const Color(0xFFF4EEE7),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                            color: selected ? _brown : _border),
                      ),
                      child: Center(
                        child: Text(stream,
                            style: TextStyle(
                                color: selected ? Colors.white : _ink,
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _formCard() {
    final bool editing = controller.editingReviewId.value != null;
    return Container(
      padding: EdgeInsets.all(15.w),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel('Student portrait'),
          SizedBox(height: 8.h),
          _portraitPicker(),
          SizedBox(height: 14.h),
          _fieldLabel('Student name'),
          SizedBox(height: 7.h),
          _textField(
            controller.nameController,
            hint: 'e.g. Aman Verma',
            maxLines: 1,
          ),
          SizedBox(height: 13.h),
          _fieldLabel('Student review'),
          SizedBox(height: 7.h),
          _textField(
            controller.reviewController,
            hint: 'Write what the student says about learning at PKC...',
            maxLines: 4,
          ),
          SizedBox(height: 14.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Position in row'),
                    SizedBox(height: 6.h),
                    Obx(() => DropdownButtonFormField<int>(
                      value: controller.sortOrder.value,
                      decoration: _inputDecoration(),
                      items: [1, 2, 3]
                          .map((value) => DropdownMenuItem(
                          value: value,
                          child: Text('Position $value')))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) controller.sortOrder.value = value;
                      },
                    )),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Show in app'),
                    SizedBox(height: 6.h),
                    Container(
                      height: 49.h,
                      padding: EdgeInsets.symmetric(horizontal: 9.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFBF8F4),
                        border: Border.all(color: _border),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Obx(() => Row(
                        children: [
                          Expanded(
                            child: Text(
                                controller.isActive.value ? 'Visible' : 'Hidden',
                                style: TextStyle(
                                    color: _ink,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w600)),
                          ),
                          Switch.adaptive(
                            value: controller.isActive.value,
                            activeColor: _brown,
                            onChanged: (value) =>
                            controller.isActive.value = value,
                          ),
                        ],
                      )),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: Obx(() => ElevatedButton.icon(
              onPressed: controller.isSaving.value
                  ? null
                  : controller.saveReview,
              icon: controller.isSaving.value
                  ? SizedBox(
                  width: 16.w,
                  height: 16.w,
                  child: const CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
                  : Icon(editing ? Icons.save_rounded : Icons.add_rounded,
                  size: 18.sp),
              label: Text(editing ? 'Update Review' : 'Save Student Review',
                  style: TextStyle(
                      fontSize: 12.sp, fontWeight: FontWeight.w800)),
              style: ElevatedButton.styleFrom(
                backgroundColor: _brown,
                foregroundColor: Colors.white,
                disabledBackgroundColor: _brown.withValues(alpha: .5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13.r)),
                elevation: 0,
              ),
            )),
          ),
          if (editing) ...[
            SizedBox(height: 8.h),
            Center(
              child: TextButton(
                onPressed: controller.clearForm,
                child: Text('Cancel editing',
                    style: TextStyle(color: _muted, fontSize: 11.sp)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _portraitPicker() {
    return Obx(() {
      final File? file = controller.selectedPortrait.value;
      final String url = controller.existingImageUrl.value;
      return InkWell(
        onTap: controller.pickPortrait,
        borderRadius: BorderRadius.circular(15.r),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(11.w),
          decoration: BoxDecoration(
            color: const Color(0xFFFBF8F4),
            border: Border.all(color: _border),
            borderRadius: BorderRadius.circular(15.r),
          ),
          child: Row(
            children: [
              Container(
                width: 68.w,
                height: 76.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0E8DE),
                  borderRadius: BorderRadius.circular(11.r),
                ),
                clipBehavior: Clip.antiAlias,
                child: file != null
                    ? Image.file(file, fit: BoxFit.contain)
                    : url.isNotEmpty
                    ? Image.network(url, fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Icon(
                        Icons.person_rounded,
                        color: _muted,
                        size: 30.sp))
                    : Icon(Icons.person_add_alt_1_rounded,
                    color: _brown, size: 28.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(file != null || url.isNotEmpty
                        ? 'Change student portrait'
                        : 'Upload student portrait',
                        style: TextStyle(
                            color: _ink,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w800)),
                    SizedBox(height: 4.h),
                    Text('PNG, JPG, WEBP and other gallery image formats',
                        style: TextStyle(
                            color: _muted, fontSize: 9.sp, height: 1.3)),
                    SizedBox(height: 5.h),
                    Text('Transparent cutout images work beautifully',
                        style: TextStyle(
                            color: _brown,
                            fontSize: 9.sp,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              Icon(Icons.cloud_upload_outlined,
                  color: _brown, size: 22.sp),
            ],
          ),
        ),
      );
    });
  }

  Widget _savedReviews() {
    if (controller.isLoading.value) {
      return const Center(
          child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator()));
    }
    if (controller.reviews.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 25.h, horizontal: 18.w),
        decoration: _cardDecoration(),
        child: Column(
          children: [
            Icon(Icons.rate_review_outlined, color: _gold, size: 30.sp),
            SizedBox(height: 8.h),
            Text('No student reviews yet',
                style: TextStyle(
                    color: _ink, fontSize: 12.sp, fontWeight: FontWeight.w800)),
            SizedBox(height: 4.h),
            Text('Add the first student story for this class.',
                style: TextStyle(color: _muted, fontSize: 10.sp)),
          ],
        ),
      );
    }
    return Column(
      children: controller.reviews.map((review) {
        final String name = (review['studentName'] ?? 'Student').toString();
        final String imageUrl = (review['studentImageUrl'] ?? '').toString();
        final bool active = review['isActive'] != false;
        final int order = review['sortOrder'] is num
            ? (review['sortOrder'] as num).toInt()
            : 1;
        return Container(
          margin: EdgeInsets.only(bottom: 10.h),
          padding: EdgeInsets.all(11.w),
          decoration: _cardDecoration(),
          child: Row(
            children: [
              Container(
                width: 58.w,
                height: 66.h,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0E8DE),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: imageUrl.isEmpty
                    ? Icon(Icons.person, color: _muted, size: 26.sp)
                    : Image.network(imageUrl, fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        Icon(Icons.person, color: _muted)),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: TextStyle(
                            color: _ink,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w800)),
                    SizedBox(height: 3.h),
                    Text((review['reviewText'] ?? '').toString(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: _muted, fontSize: 10.sp, height: 1.3)),
                    SizedBox(height: 5.h),
                    Text('Position $order • ${active ? 'Visible' : 'Hidden'}',
                        style: TextStyle(
                            color: active ? _brown : _muted,
                            fontSize: 9.sp,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert_rounded,
                    color: _muted, size: 20.sp),
                onSelected: (action) {
                  if (action == 'edit') controller.editReview(review);
                  if (action == 'delete') _confirmDelete(review);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
              Column(
                children: [
                  Switch.adaptive(
                    value: active,
                    activeColor: _brown,
                    onChanged: (value) =>
                        controller.toggleActive(review, value),
                  ),
                  Text('Show',
                      style: TextStyle(color: _muted, fontSize: 8.sp)),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  void _confirmDelete(Map<String, dynamic> review) {
    Get.dialog(
      AlertDialog(
        backgroundColor: _bg,
        title: const Text('Delete student review?'),
        content: const Text(
            'The review and its uploaded portrait will be permanently deleted.'),
        actions: [
          TextButton(
              onPressed: Get.back,
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteReview(review);
            },
            child: const Text('Delete',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String value) => Text(value,
      style: TextStyle(
          color: _ink, fontSize: 11.sp, fontWeight: FontWeight.w800));

  Widget _textField(
      TextEditingController textController, {
        required String hint,
        required int maxLines,
      }) {
    return TextField(
      controller: textController,
      maxLines: maxLines,
      style: TextStyle(color: _ink, fontSize: 11.sp),
      decoration: _inputDecoration(hint: hint),
    );
  }

  InputDecoration _inputDecoration({String? hint}) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: _muted.withValues(alpha: .8), fontSize: 10.sp),
    filled: true,
    fillColor: const Color(0xFFFBF8F4),
    contentPadding:
    EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
    border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: _border)),
    enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: _border)),
    focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: _gold, width: 1.4)),
  );

  BoxDecoration _cardDecoration() => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(17.r),
    border: Border.all(color: _border),
    boxShadow: [
      BoxShadow(
        color: _brown.withValues(alpha: .035),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ],
  );
}
