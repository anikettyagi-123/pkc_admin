import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/offline_cnetre_controller.dart';

class OfflineCentreFormScreen extends StatelessWidget {
  OfflineCentreFormScreen({super.key});

  final OfflineCentreController c = Get.put(OfflineCentreController());
  final ScrollController _scrollController = ScrollController();

  static const bg = Color(0xFFF8F5F0);
  static const ink = Color(0xFF30251E);
  static const brown = Color(0xFF704321);
  static const muted = Color(0xFF87796D);
  static const border = Color(0xFFE8DDD1);

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: bg,
    appBar: AppBar(
      backgroundColor: bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        onPressed: Get.back,
        icon: const Icon(Icons.arrow_back_rounded, color: ink),
      ),
      title: Text(
        c.isEditing ? 'Edit Offline Centre' : 'Add Offline Centre',
        style: TextStyle(
          fontSize: 19.sp,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
      ),
    ),
    body: Form(
      key: c.formKey,
      child: Obx(
            () => Stack(
          children: [
            ListView(
              controller: _scrollController,
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 30.h),
              children: [
                _intro(),
                SizedBox(height: 20.h),
                _section(
                  'Centre Cover Image',
                  'Horizontal 16:9 image for the student app',
                ),
                _image(
                  c.centreImage.value,
                  c.pickCentreImage,
                  'Add primary centre photo • 16:9',
                  185.h,
                  imageUrl: c.centreImageUrl.value,
                ),
                SizedBox(height: 14.h),
                _section(
                  'Additional Centre Photos',
                  'Add at least 2 more photos. Upload 3–5 images total including the primary photo.',
                ),
                _additionalCentreImages(),
                SizedBox(height: 20.h),
                _section(
                  'Basic Information',
                  'All fields in this form are required except coordinates',
                ),
                _field(
                  c.name,
                  'Centre name',
                  required: true,
                  hint: 'e.g. Govindpuram Centre',
                ),
                _field(
                  c.area,
                  'Area / locality',
                  required: true,
                  hint: 'e.g. Govindpuram, Ghaziabad',
                ),
                _field(c.address, 'Full address', required: true, maxLines: 2),
                _field(
                  c.phone,
                  'Contact number',
                  required: true,
                  keyboard: TextInputType.phone,
                ),
                _field(
                  c.email,
                  'Email address',
                  required: true,
                  keyboard: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Required';
                    if (!GetUtils.isEmail(v.trim()))
                      return 'Enter a valid email';
                    return null;
                  },
                ),
                _field(
                  c.website,
                  'Website',
                  required: true,
                  hint: 'https://...',
                ),
                _field(
                  c.openingHours,
                  'Opening hours',
                  required: true,
                  hint: 'Mon–Sat, 7 AM–8 PM',
                ),
                _field(
                  c.description,
                  'About this centre',
                  required: true,
                  maxLines: 4,
                  hint: 'Teaching approach, environment and support',
                ),
                Row(
                  children: [
                    Expanded(
                      child: _field(
                        c.latitude,
                        'Latitude (optional)',
                        keyboard: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                      ),
                    ),
                    SizedBox(width: 9.w),
                    Expanded(
                      child: _field(
                        c.longitude,
                        'Longitude (optional)',
                        keyboard: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
                _section(
                  'Classes & Streams',
                  'Select all classes offered at this centre',
                ),
                _choices(OfflineCentreController.classOptions, c.classes),
                if (c.needsStream) ...[
                  SizedBox(height: 13.h),
                  Text(
                    'Streams for 11th / 12th',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  SizedBox(height: 7.h),
                  _choices(OfflineCentreController.streamOptions, c.streams),
                ],
                SizedBox(height: 20.h),
                _section(
                  'Subjects Offered',
                  'Select all subjects taught at this centre',
                ),
                _choices(OfflineCentreController.subjectOptions, c.subjects),
                SizedBox(height: 20.h),
                _section(
                  'Facilities',
                  'Select the facilities available at this centre',
                ),
                _choices(OfflineCentreController.facilityOptions, c.facilities),
                SizedBox(height: 20.h),
                _section(
                  'Faculty',
                  'Every faculty member needs complete details and a portrait',
                ),
                ...List.generate(c.faculty.length, _facultyCard),
                OutlinedButton.icon(
                  onPressed: c.addFaculty,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Faculty Member'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: brown,
                    side: const BorderSide(color: border),
                    padding: EdgeInsets.symmetric(vertical: 13.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
                _section(
                  'Batches',
                  'Complete details for every batch you offer',
                ),
                ...List.generate(c.batches.length, _batchCard),
                OutlinedButton.icon(
                  onPressed: c.addBatch,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Batch'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: brown,
                    side: const BorderSide(color: border),
                    padding: EdgeInsets.symmetric(vertical: 13.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: border),
                  ),
                  child: SwitchListTile.adaptive(
                    value: c.isActive.value,
                    activeColor: brown,
                    onChanged: (v) => c.isActive.value = v,
                    title: Text(
                      'Centre is active',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    subtitle: Text(
                      'Only active centres should appear in the student app.',
                      style: TextStyle(fontSize: 11.sp, color: muted),
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
                _section('Uploaded Centres', 'Edit any centre to load its saved details into this form'),
                _uploadedCentres(),
                SizedBox(height: 24.h),
              ],
            ),
            if (c.isSaving.value)
              Positioned.fill(
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.2),
                  child: Center(
                    child: Container(
                      padding: EdgeInsets.all(22.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18.r),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(color: brown),
                          SizedBox(height: 14.h),
                          Text(
                            'Uploading images and saving centre…',
                            style: TextStyle(fontSize: 12.sp, color: ink),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 18.h),
      child: Obx(
            () => Padding(
          padding: EdgeInsets.only(bottom: 4.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (c.isEditing)
                TextButton.icon(
                  onPressed: c.cancelEdit,
                  icon: const Icon(Icons.close_rounded),
                  label: const Text('Cancel editing'),
                ),
              SizedBox(
                height: 54.h,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: c.isSaving.value ? null : c.saveCentre,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brown,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                  ),
                  child: Text(
                    c.isSaving.value
                        ? 'Saving Centre…'
                        : (c.isEditing ? 'Save Centre Changes' : 'Upload Offline Centre'),
                    style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _additionalCentreImages() => Obx(() {
    final totalAdditional = c.centreGalleryImages.length + c.centreGalleryImageUrls.length;
    final canAdd = totalAdditional < 4;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (totalAdditional > 0)
          SizedBox(
            height: 104.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: totalAdditional,
              separatorBuilder: (_, __) => SizedBox(width: 10.w),
              itemBuilder: (context, index) {
                final isLocal = index < c.centreGalleryImages.length;
                final image = isLocal
                    ? Image.file(c.centreGalleryImages[index], fit: BoxFit.cover)
                    : Image.network(
                  c.centreGalleryImageUrls[index - c.centreGalleryImages.length],
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(Icons.broken_image_outlined, color: brown),
                  ),
                );
                return SizedBox(
                  width: 142.w,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12.r),
                        child: image,
                      ),
                      Positioned(
                        top: 5.h,
                        right: 5.w,
                        child: Material(
                          color: Colors.black54,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => c.removeAdditionalCentreImage(index),
                            child: Padding(
                              padding: EdgeInsets.all(5.w),
                              child: Icon(Icons.close_rounded, size: 16.sp, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          )
        else
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(15.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: border),
            ),
            child: Text(
              'No additional photos selected yet.',
              style: TextStyle(fontSize: 12.sp, color: muted),
            ),
          ),
        SizedBox(height: 10.h),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: canAdd ? c.pickAdditionalCentreImages : null,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: Text(canAdd ? 'Add Additional Photos ($totalAdditional/4)' : 'Maximum 5 Images Reached'),
            style: OutlinedButton.styleFrom(
              foregroundColor: brown,
              side: const BorderSide(color: border),
              padding: EdgeInsets.symmetric(vertical: 13.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
            ),
          ),
        ),
      ],
    );
  });

  Widget _uploadedCentres() => Obx(() {
    if (c.uploadedCentres.isEmpty) {
      return Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15.r), border: Border.all(color: border)),
        child: Row(children: [const Icon(Icons.apartment_outlined, color: brown), SizedBox(width: 10.w), Expanded(child: Text('No centres uploaded yet.', style: TextStyle(color: muted, fontSize: 12.sp))) ]),
      );
    }
    return Column(children: c.uploadedCentres.map((centre) {
      final id = (centre['id'] ?? '').toString();
      final imageUrl = (centre['coverImageUrl'] ?? '').toString();
      final active = centre['isActive'] == true;
      return Container(
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r), border: Border.all(color: border)),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: SizedBox(width: 70.w, height: 58.h, child: imageUrl.isEmpty
                ? Container(color: bg, child: const Icon(Icons.apartment_rounded, color: brown))
                : Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: bg, child: const Icon(Icons.broken_image_outlined, color: brown)))),
          ),
          SizedBox(width: 11.w),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text((centre['name'] ?? 'Unnamed centre').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800, color: ink)),
            SizedBox(height: 4.h),
            Text((centre['area'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.sp, color: muted)),
            SizedBox(height: 4.h),
            Text(active ? 'Active' : 'Inactive', style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w700, color: active ? const Color(0xFF2E7D32) : Colors.redAccent)),
          ])),
          IconButton(
            tooltip: 'Edit centre',
            onPressed: () {
              c.editCentre(centre);
              if (_scrollController.hasClients) _scrollController.animateTo(0, duration: const Duration(milliseconds: 450), curve: Curves.easeOut);
            },
            icon: const Icon(Icons.edit_outlined, color: brown),
          ),
        ]),
      );
    }).toList());
  });

  Widget _intro() => Container(
    padding: EdgeInsets.all(17.w),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20.r),
      gradient: const LinearGradient(
        colors: [Color(0xFF79502F), Color(0xFF4D3020)],
      ),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Create a centre profile',
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                'Add the details students will see about your centre, faculty and batches.',
                style: TextStyle(
                  fontSize: 11.5.sp,
                  height: 1.4,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
        Icon(
          Icons.apartment_rounded,
          size: 40.sp,
          color: const Color(0xFFF1D3AE),
        ),
      ],
    ),
  );

  Widget _section(String title, String subtitle) => Padding(
    padding: EdgeInsets.only(bottom: 12.h),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: ink,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          subtitle,
          style: TextStyle(fontSize: 11.5.sp, color: muted, height: 1.35),
        ),
      ],
    ),
  );

  Widget _field(
      TextEditingController ctrl,
      String label, {
        bool required = false,
        String? hint,
        int maxLines = 1,
        TextInputType? keyboard,
        String? Function(String?)? validator,
      }) => Padding(
    padding: EdgeInsets.only(bottom: 10.h),
    child: TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: keyboard,
      textCapitalization: TextCapitalization.sentences,
      validator:
      validator ??
          (required
              ? (v) => v == null || v.trim().isEmpty ? 'Required' : null
              : null),
      style: TextStyle(fontSize: 13.sp, color: ink),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        labelStyle: TextStyle(fontSize: 12.sp, color: muted),
        hintStyle: TextStyle(fontSize: 11.sp, color: const Color(0xFFB2A79C)),
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: const BorderSide(color: brown, width: 1.4),
        ),
      ),
    ),
  );

  Widget _choices(List<String> options, RxList<String> selected) => Wrap(
    spacing: 7.w,
    runSpacing: 7.h,
    children: options.map((item) {
      final active = selected.contains(item);
      return FilterChip(
        label: Text(item),
        selected: active,
        showCheckmark: true,
        onSelected: (v) => c.toggle(selected, item, v),
        labelStyle: TextStyle(
          fontSize: 11.sp,
          color: active ? Colors.white : ink,
        ),
        selectedColor: brown,
        checkmarkColor: Colors.white,
        backgroundColor: Colors.white,
        side: BorderSide(color: active ? brown : border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22.r),
        ),
      );
    }).toList(),
  );

  Widget _image(
      File? file,
      VoidCallback onTap,
      String label,
      double height, {
        String? imageUrl,
        double? width,
      }) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17.r),
        child: Container(
          height: height,
          width: width ?? double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17.r),
            border: Border.all(color: border),
          ),
          child: file == null && (imageUrl == null || imageUrl.isEmpty)
              ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_photo_alternate_outlined,
                size: 34.sp,
                color: brown,
              ),
              SizedBox(height: 8.h),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'Tap to select and crop',
                style: TextStyle(fontSize: 11.sp, color: muted),
              ),
            ],
          )
              : Stack(
            fit: StackFit.expand,
            children: [
              if (file != null)
                Image.file(file, fit: BoxFit.cover)
              else
                Image.network(
                  imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(Icons.broken_image_outlined, color: brown),
                  ),
                ),
              Positioned(
                right: 10.w,
                bottom: 10.h,
                child: const CircleAvatar(
                  backgroundColor: brown,
                  child: Icon(Icons.edit_rounded, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _facultyCard(int index) {
    final f = c.faculty[index];
    return Container(
      key: ObjectKey(f),
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(13.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17.r),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Faculty member ${index + 1}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => c.removeFaculty(index),
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              ),
            ],
          ),
          _image(
            c.facultyImages[index],
                () => c.pickFacultyImage(index),
            'Faculty portrait • 3:4',
            165.h,
            width: 124.w,
            imageUrl: f.imageUrl.isEmpty ? null : f.imageUrl,
          ),
          SizedBox(height: 10.h),
          _field(f.name, 'Faculty name', required: true),
          _field(f.qualification, 'Qualification', required: true),
          _field(f.designation, 'Designation / role', required: true),
          _field(
            f.experienceYears,
            'Years of experience',
            required: true,
            keyboard: TextInputType.number,
            validator: (v) =>
            v == null || v.trim().isEmpty || int.tryParse(v.trim()) == null
                ? 'Enter years of experience'
                : null,
          ),
          _field(f.bio, 'Short introduction', required: true, maxLines: 2),
          Text(
            'Subjects taught',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
          SizedBox(height: 6.h),
          _choices(OfflineCentreController.subjectOptions, f.subjects),
        ],
      ),
    );
  }

  Widget _batchCard(int index) {
    final b = c.batches[index];
    return Container(
      key: ObjectKey(b),
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(13.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17.r),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Batch ${index + 1}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => c.removeBatch(index),
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              ),
            ],
          ),
          _field(
            b.name,
            'Batch name',
            required: true,
            hint: 'e.g. Class 11 Science Evening',
          ),
          Text(
            'Classes',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
          SizedBox(height: 6.h),
          _choices(OfflineCentreController.classOptions, b.classes),
          if (b.classes.any((x) => x == '11th' || x == '12th')) ...[
            SizedBox(height: 9.h),
            Text(
              'Streams',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
            SizedBox(height: 6.h),
            _choices(OfflineCentreController.streamOptions, b.streams),
          ],
          SizedBox(height: 9.h),
          Text(
            'Subjects',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
          SizedBox(height: 6.h),
          _choices(OfflineCentreController.subjectOptions, b.subjects),
          SizedBox(height: 8.h),
          _field(b.timing, 'Timing', required: true, hint: '4:00 PM – 6:00 PM'),
          _field(b.days, 'Days', required: true, hint: 'Monday to Saturday'),
          _field(
            b.classesPerWeek,
            'Number of classes per week',
            required: true,
            keyboard: TextInputType.number,
            validator: (v) =>
            v == null || v.trim().isEmpty || int.tryParse(v.trim()) == null
                ? 'Enter number of classes'
                : null,
          ),
          _field(
            b.monthlyFee,
            'Monthly fee (₹)',
            required: true,
            keyboard: const TextInputType.numberWithOptions(decimal: true),
            validator: (v) =>
            v == null ||
                v.trim().isEmpty ||
                double.tryParse(v.trim()) == null
                ? 'Enter monthly fee'
                : null,
          ),
          _field(
            b.notes,
            'Additional batch notes',
            required: true,
            maxLines: 2,
          ),
        ],
      ),
    );
  }
}
