import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/curusol_firebase.dart' as carousel;



/// Admin manager for the PKC home carousel.
class CarouselManagerView extends StatelessWidget {
  CarouselManagerView({super.key});

  static const Color _bg = Color(0xFFF8F5F0);
  static const Color _ink = Color(0xFF30251E);
  static const Color _brown = Color(0xFF704321);
  static const Color _muted = Color(0xFF87796D);
  static const Color _border = Color(0xFFE9DED2);
  static const Color _gold = Color(0xFFC49A5A);

  final carousel.CarouselController controller = Get.put(carousel.CarouselController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        foregroundColor: _ink,
        title: Text('Home Carousel Manager',
            style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.w800)),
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
              _heading('Create carousel content', 'Choose a content type and add its details'),
              SizedBox(height: 10.h),
              _typeSelector(),
              SizedBox(height: 12.h),
              _formCard(),
              SizedBox(height: 22.h),
              _heading('Existing carousel items', 'Manage visibility and queue order'),
              SizedBox(height: 10.h),
              _itemsList(),
            ],
          ),
        )),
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
              Text('PKC HOME EXPERIENCE',
                  style: TextStyle(
                    color: const Color(0xFFF3D9B9),
                    fontSize: 10.sp,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w800,
                  )),
              SizedBox(height: 8.h),
              Text('Keep your home\nscreen engaging.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20.sp,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                  )),
              SizedBox(height: 7.h),
              Text('Publish announcements, introduce teachers and celebrate achievers.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .78),
                    fontSize: 11.sp,
                    height: 1.4,
                  )),
            ],
          ),
        ),
        SizedBox(width: 10.w),
        Icon(Icons.view_carousel_rounded, size: 48.sp, color: const Color(0xFFF3D9B9)),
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
            Text(title, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800, color: _ink)),
            SizedBox(height: 2.h),
            Text(subtitle, style: TextStyle(fontSize: 10.5.sp, color: _muted)),
          ],
        ),
      ),
    ],
  );

  Widget _typeSelector() => Row(
    children: [
      _typeChip('announcement', 'Announcement', Icons.campaign_rounded),
      SizedBox(width: 7.w),
      _typeChip('teacher', 'Teacher', Icons.person_rounded),
      SizedBox(width: 7.w),
      _typeChip('topper', 'Topper', Icons.emoji_events_rounded),
    ],
  );

  Widget _typeChip(String value, String label, IconData icon) {
    final selected = controller.selectedType.value == value;
    return Expanded(
      child: InkWell(
        onTap: () => controller.changeType(value),
        borderRadius: BorderRadius.circular(13.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 5.w),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFF2E6D6) : Colors.white,
            borderRadius: BorderRadius.circular(13.r),
            border: Border.all(color: selected ? _brown : _border, width: selected ? 1.3 : 1),
          ),
          child: Column(
            children: [
              Icon(icon, color: selected ? _brown : _muted, size: 20.sp),
              SizedBox(height: 4.h),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 9.5.sp, fontWeight: FontWeight.w800, color: selected ? _brown : _muted)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _formCard() => _surface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                controller.isEditing ? 'EDIT ${controller.selectedType.value.toUpperCase()}' : 'NEW ${controller.selectedType.value.toUpperCase()}',
                style: TextStyle(fontSize: 11.sp, letterSpacing: .8, fontWeight: FontWeight.w800, color: _brown),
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
        _label(controller.isTeacher ? 'TEACHER NAME' : 'TITLE'),
        SizedBox(height: 6.h),
        TextField(
          controller: controller.titleController,
          textCapitalization: TextCapitalization.words,
          decoration: _input('Enter title'),
        ),
        if (controller.isTeacher) ...[
          SizedBox(height: 12.h),
          _label('SUBJECT'),
          SizedBox(height: 6.h),
          TextField(
            controller: controller.subjectController,
            textCapitalization: TextCapitalization.words,
            decoration: _input('e.g. Mathematics'),
          ),
        ],
        SizedBox(height: 12.h),
        _label(controller.isTeacher ? 'TRANSPARENT TEACHER IMAGE (PNG)' : 'BANNER IMAGE (16:9)'),
        SizedBox(height: 7.h),
        _imagePickerCard(),
        if (!controller.isTeacher) ...[
          SizedBox(height: 12.h),
          _label(controller.isTopper ? 'ACHIEVEMENT DESCRIPTION' : 'ANNOUNCEMENT DESCRIPTION'),
          SizedBox(height: 6.h),
          TextField(
            controller: controller.descriptionController,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: _input('Write a short description'),
          ),
        ],
        if (controller.isTopper) ...[
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(child: _label('STUDENT ACHIEVEMENTS')),
              TextButton.icon(
                onPressed: controller.addStudent,
                icon: const Icon(Icons.add_rounded, size: 17),
                label: const Text('Add student'),
              ),
            ],
          ),
          ...List.generate(controller.students.length, _studentFields),
        ],
        SizedBox(height: 12.h),
        _label('QUEUE ORDER'),
        SizedBox(height: 6.h),
        TextField(
          controller: controller.orderController,
          keyboardType: TextInputType.number,
          decoration: _input('1 = first in carousel'),
        ),
        SizedBox(height: 6.h),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          activeColor: _brown,
          value: controller.isActive.value,
          onChanged: (value) => controller.isActive.value = value,
          title: Text('Enabled',
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: _ink)),
          subtitle: Text(
            controller.isAnnouncement
                ? 'Enabling a new announcement replaces the previous active announcement.'
                : 'Disabled items remain saved but are hidden from the student carousel.',
            style: TextStyle(fontSize: 10.sp, color: _muted),
          ),
        ),
        SizedBox(height: 8.h),
        SizedBox(
          width: double.infinity,
          height: 48.h,
          child: ElevatedButton.icon(
            onPressed: controller.isSaving.value ? null : controller.saveItem,
            style: ElevatedButton.styleFrom(
              backgroundColor: _brown,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13.r)),
            ),
            icon: controller.isSaving.value
                ? SizedBox(width: 17.w, height: 17.w, child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.cloud_upload_rounded, size: 19),
            label: Text(controller.isEditing ? 'Save changes' : 'Publish carousel item',
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w800)),
          ),
        ),
      ],
    ),
  );

  Widget _imagePickerCard() => InkWell(
    onTap: controller.isPickingImage.value ? null : controller.pickImage,
    borderRadius: BorderRadius.circular(14.r),
    child: Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF8),
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        children: [
          if (controller.selectedImage.value != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: Image.file(
                controller.selectedImage.value!,
                width: double.infinity,
                height: 150.h,
                fit: controller.isTeacher ? BoxFit.contain : BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined),
              ),
            )
          else if ((controller.editingImageUrl.value ?? '').isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: Image.network(
                controller.editingImageUrl.value!,
                width: double.infinity,
                height: 150.h,
                fit: controller.isTeacher ? BoxFit.contain : BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined),
              ),
            )
          else
            Container(
              height: 105.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFF6F0E7),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(Icons.add_photo_alternate_outlined, color: _brown, size: 34.sp),
            ),
          SizedBox(height: 9.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.photo_library_outlined, size: 16.sp, color: _brown),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  controller.isPickingImage.value
                      ? 'Opening gallery…'
                      : controller.selectedImageName.value.isNotEmpty
                      ? controller.selectedImageName.value
                      : controller.isTeacher
                      ? 'Choose transparent PNG image'
                      : 'Choose and crop 16:9 banner',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10.5.sp, color: _brown, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _studentFields(int index) {
    final draft = controller.students[index];
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(11.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF8),
        borderRadius: BorderRadius.circular(13.r),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text('Student ${index + 1}', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w800, color: _brown))),
              if (controller.students.length > 1)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => controller.removeStudent(index),
                  icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade400, size: 19.sp),
                ),
            ],
          ),
          TextField(controller: draft.name, textCapitalization: TextCapitalization.words, decoration: _input('Student name')),
          SizedBox(height: 8.h),
          TextField(controller: draft.result, decoration: _input('Marks / percentage (e.g. 95.4%)')),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(child: TextField(controller: draft.className, decoration: _input('Class'))),
              SizedBox(width: 8.w),
              Expanded(child: TextField(controller: draft.year, keyboardType: TextInputType.number, decoration: _input('Exam year'))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _itemsList() {
    if (controller.isLoading.value) {
      return const Center(child: Padding(
        padding: EdgeInsets.all(24),
        child: CircularProgressIndicator(color: _brown),
      ));
    }
    if (controller.items.isEmpty) {
      return _surface(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 22.h),
            child: Column(
              children: [
                Icon(Icons.view_carousel_outlined, size: 34.sp, color: _muted),
                SizedBox(height: 8.h),
                Text('No carousel items yet', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: _ink)),
                SizedBox(height: 3.h),
                Text('Create your first announcement, teacher or topper banner above.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 10.sp, color: _muted)),
              ],
            ),
          ),
        ),
      );
    }

    final records = controller.items.toList();
    return Column(
      children: records.map(_itemTile).toList(),
    );
  }

  Widget _itemTile(Map<String, dynamic> item) {
    final type = (item['type'] ?? '').toString();
    final active = item['isActive'] != false;
    final title = (item['title'] ?? '').toString();
    final imageUrl = (item['imageUrl'] ?? '').toString();
    final order = (item['order'] ?? '-').toString();
    final icon = type == 'teacher'
        ? Icons.person_rounded
        : type == 'topper'
        ? Icons.emoji_events_rounded
        : Icons.campaign_rounded;

    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(11.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: imageUrl.isEmpty
                ? Container(width: 70.w, height: 58.h, color: const Color(0xFFF2E9DF), child: Icon(icon, color: _brown))
                : Image.network(
              imageUrl,
              width: 70.w,
              height: 58.h,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 70.w, height: 58.h,
                color: const Color(0xFFF2E9DF),
                child: Icon(icon, color: _brown),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(type.toUpperCase(),
                    style: TextStyle(fontSize: 8.5.sp, letterSpacing: .8, color: _gold, fontWeight: FontWeight.w800)),
                SizedBox(height: 3.h),
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w800, color: _ink)),
                SizedBox(height: 3.h),
                Text('Queue: $order  •  ${active ? 'Enabled' : 'Disabled'}',
                    style: TextStyle(fontSize: 9.5.sp, color: _muted)),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'edit') controller.editItem(item);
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
            onChanged: (value) => controller.toggleItem(item, value),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(Map<String, dynamic> item) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete carousel item?'),
        content: const Text('This will remove the record and its uploaded image from Firebase Storage.'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteItem(item);
            },
            child: Text('Delete', style: TextStyle(color: Colors.red.shade700)),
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
    hintStyle: TextStyle(fontSize: 11.sp, color: const Color(0xFFB0A397)),
    filled: true,
    fillColor: const Color(0xFFFFFCF8),
    contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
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
