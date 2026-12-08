import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/study_controllers.dart';
import '../controllers/universal_notification_controller.dart';


/// Admin screen for building a class/course syllabus and uploading material.
/// It is intentionally not added to the Admin Welcome Screen yet.
class StudyMaterialView extends StatelessWidget {
  StudyMaterialView({super.key});

  static const Color _bg = Color(0xFFF8F5F0);
  static const Color _ink = Color(0xFF30251E);
  static const Color _brown = Color(0xFF704321);
  static const Color _muted = Color(0xFF87796D);
  static const Color _border = Color(0xFFE9DED2);
  static const Color _gold = Color(0xFFC49A5A);

  final StudyMaterialController controller =
  Get.put(StudyMaterialController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        foregroundColor: _ink,
        title: Text(
          'Study Material Manager',
          style: TextStyle(
            fontSize: 17.sp,
            fontWeight: FontWeight.w800,
            color: _ink,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: Obx(
              () => SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 30.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _introCard(),
                SizedBox(height: 18.h),
                _sectionHeading('1. Choose learning program', 'Class or independent course'),
                SizedBox(height: 9.h),
                _programCard(),
                if (controller.selectedProgramId.value != null) ...[
                  SizedBox(height: 18.h),
                  _sectionHeading('2. Build the structure', controller.programType.value == 'class'
                      ? 'Choose a standard subject → Chapter → Topic'
                      : 'Add course subjects → Chapter → Topic'),
                  SizedBox(height: 9.h),
                  _structureCard(),
                ],
                if (controller.selectedChapterId.value != null ||
                    controller.isSubjectWisePyq) ...[
                  SizedBox(height: 18.h),
                  _sectionHeading(
                    '3. Upload study material',
                    controller.isSubjectWisePyq
                        ? 'Upload a complete previous-year paper for this subject'
                        : 'Add chapter-level or topic-level content',
                  ),
                  SizedBox(height: 9.h),
                  _materialFormCard(),
                  SizedBox(height: 18.h),
                  _sectionHeading('Uploaded material', 'Manage visibility in the student app'),
                  SizedBox(height: 9.h),
                  _uploadedMaterialsCard(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _introCard() {
    return Container(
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
                  'PKC ACADEMIC LIBRARY',
                  style: TextStyle(
                    color: const Color(0xFFF3D9B9),
                    fontSize: 11.sp,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Create once.\nReach every learner.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19.sp,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 7.h),
                Text(
                  'Organise classes and courses, then add topic-wise notes, questions, PDFs and videos.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .78),
                    fontSize: 11.5.sp,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 9.w),
          Container(
            width: 61.w,
            height: 61.w,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .11),
              shape: BoxShape.circle,
              border: Border.all(color: _gold.withValues(alpha: .8), width: 1.4),
            ),
            child: Icon(Icons.auto_stories_rounded, color: const Color(0xFFF3D9B9), size: 31.sp),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(String title, String subtitle) {
    return Row(
      children: [
        Container(
          width: 4.w,
          height: 28.h,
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
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800, color: _ink),
              ),
              SizedBox(height: 2.h),
              Text(subtitle, style: TextStyle(fontSize: 10.5.sp, color: _muted)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _programCard() {
    return _surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('PROGRAM TYPE', style: _labelStyle()),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: _programTypeOption(
                  title: 'Academic Class',
                  subtitle: '8th to 12th',
                  icon: Icons.school_rounded,
                  value: 'class',
                ),
              ),
              SizedBox(width: 9.w),
              Expanded(
                child: _programTypeOption(
                  title: 'Course',
                  subtitle: 'JEE, B.Com, CA…',
                  icon: Icons.workspace_premium_rounded,
                  value: 'course',
                ),
              ),
            ],
          ),
          SizedBox(height: 15.h),
          if (controller.programType.value == 'class') ...[
            _label('SELECT CLASS'),
            SizedBox(height: 6.h),
            DropdownButtonFormField<String>(
              value: controller.selectedClass.value,
              isExpanded: true,
              decoration: _inputDecoration('Choose class'),
              items: StudyMaterialController.classOptions
                  .map((value) => DropdownMenuItem(value: value, child: Text('Class $value')))
                  .toList(),
              onChanged: (value) {
                controller.selectedClass.value = value;
                controller.selectedStream.value = null;
                controller.selectedProgramId.value = null;
                controller.selectedProgramTitle.value = null;
                controller.resetAfterProgramSelection();
              },
            ),
            if (controller.needsStream) ...[
              SizedBox(height: 11.h),
              _label('SELECT STREAM'),
              SizedBox(height: 6.h),
              DropdownButtonFormField<String>(
                value: controller.selectedStream.value,
                isExpanded: true,
                decoration: _inputDecoration('Science or Commerce'),
                items: StudyMaterialController.streamOptions
                    .map((value) => DropdownMenuItem(value: value, child: Text(value)))
                    .toList(),
                onChanged: (value) {
                  controller.selectedStream.value = value;
                  controller.selectedProgramId.value = null;
                  controller.selectedProgramTitle.value = null;
                  controller.resetAfterProgramSelection();
                },
              ),
            ],
            SizedBox(height: 12.h),
            _primaryButton(
              label: 'Load Class',
              icon: Icons.arrow_forward_rounded,
              isLoading: controller.isLoadingProgram.value,
              onTap: controller.selectClassProgram,
            ),
          ] else ...[
            _label('EXISTING COURSES'),
            SizedBox(height: 6.h),
            DropdownButtonFormField<String>(
              value: controller.selectedProgramId.value,
              isExpanded: true,
              decoration: _inputDecoration('Select JEE Main, B.Com, CA…'),
              items: controller.courses
                  .map((course) => DropdownMenuItem<String>(
                value: course['id'].toString(),
                child: Text((course['title'] ?? '').toString(), overflow: TextOverflow.ellipsis),
              ))
                  .toList(),
              onChanged: controller.selectCourse,
            ),
            if (controller.isLoadingCourses.value)
              Padding(
                padding: EdgeInsets.only(top: 7.h),
                child: const LinearProgressIndicator(minHeight: 2),
              ),
            SizedBox(height: 14.h),
            Divider(color: _border, height: 1),
            SizedBox(height: 13.h),
            Text('CREATE A NEW COURSE', style: _labelStyle()),
            SizedBox(height: 8.h),
            TextField(
              controller: controller.courseNameController,
              decoration: _inputDecoration('e.g. JEE Main, B.Com, CA Foundation'),
              textCapitalization: TextCapitalization.words,
            ),
            SizedBox(height: 8.h),
            TextField(
              controller: controller.courseDescriptionController,
              minLines: 2,
              maxLines: 3,
              decoration: _inputDecoration('Short course description (optional)'),
            ),
            SizedBox(height: 10.h),
            _secondaryButton(
              label: 'Create Course',
              icon: Icons.add_rounded,
              isLoading: controller.isLoadingProgram.value,
              onTap: controller.createCourse,
            ),
            if (controller.courses.isNotEmpty) ...[
              SizedBox(height: 14.h),
              Divider(color: _border, height: 1),
              SizedBox(height: 12.h),
              _label('MANAGE COURSES & HOME PRIORITY'),
              SizedBox(height: 8.h),
              ...controller.courses.map(_courseManagementRow),
            ],
          ],
          if (controller.selectedProgramId.value != null) ...[
            SizedBox(height: 12.h),
            _selectedPathChip(
              icon: Icons.account_tree_rounded,
              label: controller.selectedProgramTitle.value ?? 'Selected program',
            ),
          ],
        ],
      ),
    );
  }

  Widget _programTypeOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required String value,
  }) {
    final bool selected = controller.programType.value == value;
    return InkWell(
      onTap: () => controller.setProgramType(value),
      borderRadius: BorderRadius.circular(14.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.all(11.w),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF2E6D6) : const Color(0xFFFFFCF8),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: selected ? _brown : _border, width: selected ? 1.3 : 1),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? _brown : _muted, size: 22.sp),
            SizedBox(width: 7.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w800, color: _ink)),
                  SizedBox(height: 2.h),
                  Text(subtitle, style: TextStyle(fontSize: 11.sp, color: _muted)),
                ],
              ),
            ),
            if (selected) Icon(Icons.check_circle_rounded, color: _brown, size: 17.sp),
          ],
        ),
      ),
    );
  }

  Widget _structureCard() {
    return _surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _structureDropdown(
            label: 'SUBJECT',
            hint: 'Select subject',
            value: controller.selectedSubjectId.value,
            items: controller.subjects,
            onChanged: controller.selectSubject,
            loading: controller.isLoadingSubjects.value,
          ),
          if (controller.selectedSubjectId.value != null) ...[
            SizedBox(height: 5.h),
            _editStructureAction(
              label: 'Edit selected subject',
              onTap: () {
                final record = _findRecord(controller.subjects, controller.selectedSubjectId.value);
                if (record != null) _editSubjectDialog(record);
              },
            ),
          ],
          SizedBox(height: 8.h),
          if (controller.programType.value == 'class') ...[
            _label('ADD SUBJECT FROM CLASS CATALOGUE'),
            SizedBox(height: 6.h),
            DropdownButtonFormField<String>(
              value: controller.selectedClassCatalogSubjectId.value,
              isExpanded: true,
              decoration: _inputDecoration('Choose a subject for this class'),
              items: controller.availableClassSubjects
                  .map((subject) => DropdownMenuItem<String>(
                value: subject['id'],
                child: Text(subject['title'] ?? ''),
              ))
                  .toList(),
              onChanged: controller.availableClassSubjects.isEmpty
                  ? null
                  : (value) => controller.selectedClassCatalogSubjectId.value = value,
            ),
            SizedBox(height: 8.h),
            _secondaryButton(
              label: 'Add Selected Subject',
              icon: Icons.add_rounded,
              isLoading: controller.isLoadingSubjects.value,
              onTap: controller.addSelectedClassSubject,
            ),
            SizedBox(height: 5.h),
            Text(
              'Choose from the predefined subjects. Subject names cannot be typed manually for classes.',
              style: TextStyle(fontSize: 9.5.sp, color: _muted, height: 1.35),
            ),
          ] else ...[
            _addStructureRow(
              controller: controller.subjectNameController,
              hint: 'Add a subject',
              buttonLabel: 'Add Subject',
              onTap: controller.addSubject,
            ),
          ],
          if (controller.selectedSubjectId.value != null) ...[
            SizedBox(height: 10.h),
            _secondaryButton(
              label: controller.isSubjectWisePyq
                  ? 'Subject-wise PYQ Paper Selected'
                  : 'Upload Subject-wise PYQ Paper',
              icon: Icons.menu_book_rounded,
              isLoading: controller.isLoadingMaterials.value ||
                  controller.isSavingMaterial.value,
              onTap: controller.startSubjectWisePyq,
            ),
            SizedBox(height: 4.h),
            Text(
              'This uploads a complete paper directly under the subject. No chapter is required.',
              style: TextStyle(fontSize: 9.5.sp, color: _muted, height: 1.35),
            ),
          ],
          Padding(
            padding: EdgeInsets.symmetric(vertical: 13.h),
            child: Divider(color: _border, height: 1),
          ),
          _structureDropdown(
            label: 'CHAPTER',
            hint: 'Select chapter',
            value: controller.selectedChapterId.value,
            items: controller.chapters,
            onChanged: controller.selectChapter,
            loading: controller.isLoadingChapters.value,
            enabled: controller.selectedSubjectId.value != null,
          ),
          if (controller.selectedChapterId.value != null) ...[
            SizedBox(height: 5.h),
            _editStructureAction(
              label: 'Edit selected chapter',
              onTap: () {
                final record = _findRecord(controller.chapters, controller.selectedChapterId.value);
                if (record != null) _editChapterDialog(record);
              },
            ),
          ],
          SizedBox(height: 8.h),
          _addStructureRow(
            controller: controller.chapterNameController,
            hint: 'Add a chapter',
            buttonLabel: 'Add Chapter',
            onTap: controller.addChapter,
            enabled: controller.selectedSubjectId.value != null,
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 13.h),
            child: Divider(color: _border, height: 1),
          ),
          _structureDropdown(
            label: 'TOPIC (OPTIONAL)',
            hint: 'Chapter-level material',
            value: controller.selectedTopicId.value ?? '',
            items: <Map<String, dynamic>>[
              <String, dynamic>{'id': '', 'title': 'Chapter-level material'},
              ...controller.topics,
            ],
            onChanged: (value) => controller.selectTopic(value == '' ? null : value),
            loading: controller.isLoadingTopics.value,
            enabled: controller.selectedChapterId.value != null,
          ),
          if (controller.selectedTopicId.value != null) ...[
            SizedBox(height: 5.h),
            _editStructureAction(
              label: 'Edit selected topic',
              onTap: () {
                final record = _findRecord(controller.topics, controller.selectedTopicId.value);
                if (record != null) _editTopicDialog(record);
              },
            ),
          ],
          SizedBox(height: 8.h),
          _addStructureRow(
            controller: controller.topicNameController,
            hint: 'Add a topic inside this chapter',
            buttonLabel: 'Add Topic',
            onTap: controller.addTopic,
            enabled: controller.selectedChapterId.value != null,
          ),
          if (controller.selectedChapterId.value != null) ...[
            SizedBox(height: 12.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: const Color(0xFFF6F0E7),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                '${controller.selectedProgramTitle.value}  /  ${controller.selectedSubjectTitle.value}  /  ${controller.selectedChapterTitle.value}${controller.selectedTopicTitle.value == null ? '' : '  /  ${controller.selectedTopicTitle.value}'}',
                style: TextStyle(fontSize: 10.5.sp, height: 1.4, color: _brown, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _structureDropdown({
    required String label,
    required String hint,
    required String? value,
    required List<Map<String, dynamic>> items,
    required ValueChanged<String?> onChanged,
    bool loading = false,
    bool enabled = true,
  }) {
    final List<DropdownMenuItem<String>> dropdownItems = items
        .map((item) => DropdownMenuItem<String>(
      value: (item['id'] ?? '').toString(),
      child: Text((item['title'] ?? '').toString(), overflow: TextOverflow.ellipsis),
    ))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _label(label)),
            if (loading)
              SizedBox(
                width: 13.w,
                height: 13.w,
                child: const CircularProgressIndicator(strokeWidth: 1.7, color: _brown),
              ),
          ],
        ),
        SizedBox(height: 6.h),
        DropdownButtonFormField<String>(
          value: value,
          isExpanded: true,
          decoration: _inputDecoration(hint),
          items: dropdownItems,
          onChanged: enabled ? onChanged : null,
        ),
      ],
    );
  }

  Widget _addStructureRow({
    required TextEditingController controller,
    required String hint,
    required String buttonLabel,
    required VoidCallback onTap,
    bool enabled = true,
  }) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            enabled: enabled,
            textCapitalization: TextCapitalization.words,
            decoration: _inputDecoration(hint),
          ),
        ),
        SizedBox(width: 8.w),
        SizedBox(
          height: 45.h,
          child: OutlinedButton(
            onPressed: enabled ? onTap : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: _brown,
              side: BorderSide(color: enabled ? _gold : _border),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11.r)),
              padding: EdgeInsets.symmetric(horizontal: 10.w),
            ),
            child: Text(buttonLabel, style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w800)),
          ),
        ),
      ],
    );
  }

  Widget _materialFormCard() {
    return _surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('MATERIAL CATEGORY'),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 7.w,
            runSpacing: 7.h,
            children: StudyMaterialController.materialTypes.entries.map((entry) {
              final bool selected = controller.materialType.value == entry.key;
              return ChoiceChip(
                label: Text(entry.value),
                selected: selected,
                onSelected: (_) => controller.changeMaterialType(entry.key),
                selectedColor: const Color(0xFFF0E2D0),
                backgroundColor: const Color(0xFFFFFCF8),
                side: BorderSide(color: selected ? _brown : _border),
                labelStyle: TextStyle(
                  fontSize: 10.5.sp,
                  fontWeight: FontWeight.w700,
                  color: selected ? _brown : _muted,
                ),
              );
            }).toList(),
          ),
          SizedBox(height: 15.h),
          _label(controller.materialType.value == 'videos' ? 'VIDEO SOURCE' : 'CONTENT FORMAT'),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 8.w,
            children: controller.materialType.value == 'videos'
                ? <Widget>[
              _formatChip('video_url', 'YouTube Link', Icons.play_circle_outline_rounded),
            ]
                : <Widget>[
              _formatChip('text', 'Text content', Icons.notes_rounded),
              _formatChip('pdf', 'PDF document', Icons.picture_as_pdf_rounded),
            ],
          ),
          SizedBox(height: 14.h),
          _label(
            controller.materialType.value == 'videos'
                ? 'VIDEO TITLE'
                : controller.isTestSeriesType
                ? 'TEST SERIES TITLE'
                : controller.isSubjectWisePyq
                ? 'PAPER TITLE'
                : 'MATERIAL TITLE',
          ),
          SizedBox(height: 6.h),
          TextField(
            controller: controller.materialTitleController,
            textCapitalization: TextCapitalization.sentences,
            decoration: _inputDecoration(
              controller.isSubjectWisePyq
                  ? 'e.g. CBSE Board Examination'
                  : 'e.g. Introduction to Chemical Bonding',
            ),
          ),
          if (controller.isSubjectWisePyq) ...[
            SizedBox(height: 11.h),
            _label('PAPER YEAR'),
            SizedBox(height: 6.h),
            TextField(
              controller: controller.paperYearController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              decoration: _inputDecoration('Enter 4-digit exam year, e.g. 2024')
                  .copyWith(counterText: ''),
            ),
          ],
          if (!controller.isTestSeriesType) ...[
            SizedBox(height: 10.h),
            _label('SHORT DESCRIPTION (OPTIONAL)'),
            SizedBox(height: 6.h),
            TextField(
              controller: controller.materialDescriptionController,
              minLines: 2,
              maxLines: 3,
              decoration: _inputDecoration('Add a short explanation for students'),
            ),
          ],
          SizedBox(height: 13.h),
          if (controller.contentFormat.value == 'text' && controller.materialType.value != 'videos')
            _textContentEditor()
          else if (controller.contentFormat.value == 'pdf' || controller.contentFormat.value == 'video_file')
            _filePickerCard()
          else if (controller.contentFormat.value == 'video_url')
              _videoUrlEditor(),
          SizedBox(height: 12.h),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFFFFCF8),
              borderRadius: BorderRadius.circular(13.r),
              border: Border.all(color: _border),
            ),
            child: Obx(() => SwitchListTile.adaptive(
              value: controller.showOnHome.value,
              onChanged: (value) => controller.showOnHome.value = value,
              activeColor: _brown,
              contentPadding: EdgeInsets.symmetric(horizontal: 12.w),
              title: Text('Show on Home Screen', style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w800, color: _ink)),
              subtitle: Text(
                controller.showOnHome.value
                    ? 'Eligible to appear in the relevant subject section.'
                    : 'Available in the chapter, but hidden from Home.',
                style: TextStyle(fontSize: 11.sp, color: _muted),
              ),
            )),
          ),
          SizedBox(height: 8.h),
          TextField(
            controller: controller.homeOrderController,
            keyboardType: TextInputType.number,
            decoration: _inputDecoration('Home priority (optional; 1 = first)').copyWith(
              helperText: 'Leave blank to add after existing items of this type.',
            ),
          ),
          SizedBox(height: 10.h),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFFFFCF8),
              borderRadius: BorderRadius.circular(13.r),
              border: Border.all(color: _border),
            ),
            child: SwitchListTile.adaptive(
              value: controller.isPublished.value,
              onChanged: (value) => controller.isPublished.value = value,
              activeColor: _brown,
              contentPadding: EdgeInsets.symmetric(horizontal: 12.w),
              title: Text('Publish immediately', style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w800, color: _ink)),
              subtitle: Text(
                controller.isPublished.value
                    ? 'Students can fetch this material.'
                    : 'Saved as draft; hidden from students.',
                style: TextStyle(fontSize: 11.sp, color: _muted),
              ),
            ),
          ),
          SizedBox(height: 14.h),
          _primaryButton(
            label: controller.isPublished.value ? 'Save & Publish Material' : 'Save as Draft',
            icon: Icons.cloud_upload_outlined,
            isLoading: controller.isSavingMaterial.value,
            onTap: controller.saveMaterial,
          ),
          if (controller.lastSavedMaterial.value?['notificationEligible'] == true) ...[
            SizedBox(height: 12.h),
            _academicNotificationButton(),
          ],
          SizedBox(height: 5.h),
          Center(
            child: Text(
              'Video cover images and PDFs are stored in Firebase Storage. Video links and study details are stored in Firestore.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10.sp, color: _muted, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }

  Widget _academicNotificationButton() {
    final Map<String, dynamic> saved = controller.lastSavedMaterial.value!;
    final String className = (saved['className'] ?? '').toString();
    final String? stream = saved['stream']?.toString();

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: controller.isSavingMaterial.value
            ? null
            : () => _showAcademicNotificationDialog(
          className: className,
          stream: stream,
          material: saved,
        ),
        icon: const Icon(Icons.notifications_active_outlined),
        label: const Text('Send Class Notification'),
        style: OutlinedButton.styleFrom(
          foregroundColor: _brown,
          side: const BorderSide(color: _gold, width: 1.2),
          padding: EdgeInsets.symmetric(vertical: 13.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          textStyle: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Future<void> _showAcademicNotificationDialog({
    required String className,
    required String? stream,
    required Map<String, dynamic> material,
  }) async {
    final UniversalNotificationController notificationController =
    Get.isRegistered<UniversalNotificationController>()
        ? Get.find<UniversalNotificationController>()
        : Get.put(UniversalNotificationController());

    final String materialTitle = (material['title'] ?? 'new study material').toString();
    final String classLabel = stream == null || stream.isEmpty
        ? 'Class $className'
        : 'Class $className • $stream';

    await Get.dialog<void>(
      AlertDialog(
        title: const Text('Send academic notification'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Target: $classLabel',
                style: TextStyle(
                  color: _brown,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'This notification will be sent only to students with completed profiles in the selected class/stream.',
                style: TextStyle(
                  color: _muted,
                  fontSize: 11.sp,
                  height: 1.35,
                ),
              ),
              SizedBox(height: 14.h),
              TextField(
                controller: notificationController.titleController,
                maxLength: 60,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notification title',
                  hintText: 'New study material uploaded',
                ),
              ),
              SizedBox(height: 8.h),
              TextField(
                controller: notificationController.messageController,
                maxLength: 250,
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Notification message',
                  hintText: 'New material is available: $materialTitle',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: notificationController.isSending.value
                ? null
                : () => Get.back(),
            child: const Text('Cancel'),
          ),
          Obx(
                () => ElevatedButton(
              onPressed: notificationController.isSending.value
                  ? null
                  : () async {
                await notificationController.sendAcademicNotification(
                  className: className,
                  stream: stream,
                  materialData: material,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _brown,
                foregroundColor: Colors.white,
              ),
              child: notificationController.isSending.value
                  ? SizedBox(
                width: 17.w,
                height: 17.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Text('Send notification'),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  Widget _formatChip(String value, String label, IconData icon) {
    final bool selected = controller.contentFormat.value == value;
    return ChoiceChip(
      avatar: Icon(icon, size: 15.sp, color: selected ? _brown : _muted),
      label: Text(label),
      selected: selected,
      onSelected: (_) => controller.changeContentFormat(value),
      selectedColor: const Color(0xFFF0E2D0),
      backgroundColor: const Color(0xFFFFFCF8),
      side: BorderSide(color: selected ? _brown : _border),
      labelStyle: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w700, color: selected ? _brown : _muted),
    );
  }

  Widget _testSeriesTextEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('TEST DURATION (MINUTES)'),
        SizedBox(height: 6.h),
        TextField(
          controller: controller.testDurationController,
          keyboardType: TextInputType.number,
          decoration: _inputDecoration('e.g. 60'),
        ),
        SizedBox(height: 10.h),
        _label('TOTAL TEST MARKS'),
        SizedBox(height: 6.h),
        TextField(
          controller: controller.testTotalMarksController,
          keyboardType: TextInputType.number,
          decoration: _inputDecoration('e.g. 100'),
        ),
        SizedBox(height: 15.h),
        Text('ADD QUESTIONS', style: _labelStyle()),
        SizedBox(height: 8.h),
        ...List<Widget>.generate(controller.testSeriesQuestionDrafts.length, (index) {
          final TestSeriesQuestionDraft draft = controller.testSeriesQuestionDrafts[index];
          return Container(
            margin: EdgeInsets.only(bottom: 9.h),
            padding: EdgeInsets.all(11.w),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFCF8),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: _border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text('QUESTION ${index + 1}', style: _labelStyle())),
                    if (controller.testSeriesQuestionDrafts.length > 1)
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => controller.removeTestSeriesQuestionDraft(index),
                        icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade400, size: 19.sp),
                      ),
                  ],
                ),
                SizedBox(height: 6.h),
                TextField(
                  controller: draft.question,
                  minLines: 2,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _inputDecoration('Enter question text only'),
                ),
                SizedBox(height: 9.h),
                _label('QUESTION MARKS'),
                SizedBox(height: 5.h),
                TextField(
                  controller: draft.marks,
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration('Marks for this question'),
                ),
                SizedBox(height: 9.h),
                _label('IMPORTANCE'),
                SizedBox(height: 5.h),
                Obx(() => DropdownButtonFormField<String>(
                  value: draft.importance.value,
                  isExpanded: true,
                  decoration: _inputDecoration('Select importance'),
                  items: const <String>['Normal', 'Important', 'Very Important', 'Most Important']
                      .map((value) => DropdownMenuItem<String>(value: value, child: Text(value)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) draft.importance.value = value;
                  },
                )),
              ],
            ),
          );
        }),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: controller.addTestSeriesQuestionDraft,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add another question'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _brown,
              side: BorderSide(color: _gold),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11.r)),
            ),
          ),
        ),
        SizedBox(height: 5.h),
        Text(
          'Add question text only. No MCQ options or answers are required.',
          style: TextStyle(fontSize: 11.sp, color: _muted, height: 1.35),
        ),
      ],
    );
  }

  Widget _textContentEditor() {
    if (controller.isTestSeriesType) {
      return _testSeriesTextEditor();
    }

    if (controller.materialType.value == 'mcq') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ADD MULTIPLE-CHOICE QUESTIONS', style: _labelStyle()),
          SizedBox(height: 8.h),
          ...List<Widget>.generate(controller.mcqDrafts.length, (index) {
            final StudyMcqDraft draft = controller.mcqDrafts[index];
            return Container(
              margin: EdgeInsets.only(bottom: 9.h),
              padding: EdgeInsets.all(11.w),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFCF8),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: _border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('QUESTION ${index + 1}', style: _labelStyle())),
                      if (controller.mcqDrafts.length > 1)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => controller.removeMcqDraft(index),
                          icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade400, size: 19.sp),
                        ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  TextField(
                    controller: draft.question,
                    minLines: 2,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: _inputDecoration('Enter MCQ question'),
                  ),
                  SizedBox(height: 9.h),
                  ...List<Widget>.generate(4, (optionIndex) => Padding(
                    padding: EdgeInsets.only(bottom: 7.h),
                    child: TextField(
                      controller: draft.options[optionIndex],
                      textCapitalization: TextCapitalization.sentences,
                      decoration: _inputDecoration('Option ${String.fromCharCode(65 + optionIndex)}'),
                    ),
                  )),
                  SizedBox(height: 3.h),
                  Text('CORRECT ANSWER', style: _labelStyle()),
                  SizedBox(height: 5.h),
                  Obx(() => DropdownButtonFormField<int>(
                    value: draft.correctOptionIndex.value,
                    isExpanded: true,
                    decoration: _inputDecoration('Select correct option'),
                    items: List<DropdownMenuItem<int>>.generate(4, (optionIndex) =>
                        DropdownMenuItem<int>(
                          value: optionIndex,
                          child: Text('Option ${String.fromCharCode(65 + optionIndex)}'),
                        ),
                    ),
                    onChanged: (value) {
                      if (value != null) draft.correctOptionIndex.value = value;
                    },
                  )),
                ],
              ),
            );
          }),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: controller.addMcqDraft,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add another MCQ'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _brown,
                side: BorderSide(color: _gold),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11.r)),
              ),
            ),
          ),
          SizedBox(height: 5.h),
          Text(
            'Each question must have four options. Select the correct option before saving.',
            style: TextStyle(fontSize: 11.sp, color: _muted, height: 1.35),
          ),
        ],
      );
    }

    if (controller.materialType.value == 'important_questions' || controller.materialType.value == 'pyq') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            controller.materialType.value == 'pyq'
                ? 'ADD PREVIOUS-YEAR QUESTIONS & ANSWERS'
                : 'ADD IMPORTANT QUESTIONS & ANSWERS',
            style: _labelStyle(),
          ),
          SizedBox(height: 8.h),
          ...List<Widget>.generate(controller.questionDrafts.length, (index) {
            final StudyQuestionDraft draft = controller.questionDrafts[index];
            return Container(
              margin: EdgeInsets.only(bottom: 9.h),
              padding: EdgeInsets.all(11.w),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFCF8),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: _border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('QUESTION ${index + 1}', style: _labelStyle()),
                      ),
                      if (controller.questionDrafts.length > 1)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => controller.removeQuestionDraft(index),
                          icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade400, size: 19.sp),
                        ),
                    ],
                  ),
                  if (controller.materialType.value == 'pyq' &&
                      !controller.isSubjectWisePyq) ...[
                    SizedBox(height: 5.h),
                    TextField(
                      controller: draft.year,
                      decoration: _inputDecoration('Year / exam (optional), e.g. 2024 Board'),
                    ),
                  ],
                  SizedBox(height: 7.h),
                  TextField(
                    controller: draft.question,
                    minLines: 2,
                    maxLines: 4,
                    decoration: _inputDecoration('Enter question'),
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  SizedBox(height: 7.h),
                  TextField(
                    controller: draft.answer,
                    minLines: 2,
                    maxLines: 5,
                    decoration: _inputDecoration('Enter answer / solution'),
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ],
              ),
            );
          }),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: controller.addQuestionDraft,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add another question'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _brown,
                side: BorderSide(color: _gold),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11.r)),
              ),
            ),
          ),
          SizedBox(height: 5.h),
          Text(
            'Every text question requires its own answer. For scanned questions, select PDF format instead.',
            style: TextStyle(fontSize: 11.sp, color: _muted, height: 1.35),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(controller.materialType.value == 'summary' ? 'SUMMARY TEXT' : 'NOTES TEXT'),
        SizedBox(height: 6.h),
        TextField(
          controller: controller.textContentController,
          minLines: 7,
          maxLines: 16,
          textCapitalization: TextCapitalization.sentences,
          decoration: _inputDecoration('Write or paste study material here…').copyWith(alignLabelWithHint: true),
        ),
      ],
    );
  }

  Widget _filePickerCard() {
    final bool isPdf = controller.contentFormat.value == 'pdf';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(isPdf ? 'PDF DOCUMENT' : 'VIDEO FILE'),
        SizedBox(height: 7.h),
        InkWell(
          onTap: controller.isPickingAttachment.value ? null : controller.pickAttachment,
          borderRadius: BorderRadius.circular(14.r),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(15.w),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFCF8),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: _gold, style: BorderStyle.solid),
            ),
            child: Column(
              children: [
                Icon(isPdf ? Icons.picture_as_pdf_rounded : Icons.video_file_rounded, color: _brown, size: 30.sp),
                SizedBox(height: 6.h),
                Text(
                  controller.selectedAttachmentName.value.isEmpty
                      ? (isPdf ? 'Choose PDF file' : 'Choose video file')
                      : controller.selectedAttachmentName.value,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.sp, color: _ink, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 3.h),
                Text(
                  isPdf ? 'PDF format' : 'MP4, MOV or another supported video format',
                  style: TextStyle(fontSize: 11.sp, color: _muted),
                ),
                if (controller.isPickingAttachment.value) ...[
                  SizedBox(height: 9.h),
                  const LinearProgressIndicator(minHeight: 2),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _videoUrlEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('YOUTUBE VIDEO LINK'),
        SizedBox(height: 6.h),
        TextField(
          controller: controller.videoUrlController,
          keyboardType: TextInputType.url,
          decoration: _inputDecoration('Paste YouTube video link'),
        ),
        SizedBox(height: 5.h),
        Text('Paste the YouTube watch link for this lesson.', style: TextStyle(fontSize: 11.sp, color: _muted)),
        SizedBox(height: 14.h),
        _videoThumbnailPickerCard(),
      ],
    );
  }

  Widget _videoThumbnailPickerCard() {
    final File? image = controller.selectedVideoThumbnail.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('VIDEO COVER IMAGE • 16:9'),
        SizedBox(height: 7.h),
        InkWell(
          onTap: controller.isPickingVideoThumbnail.value
              ? null
              : controller.pickVideoThumbnail,
          borderRadius: BorderRadius.circular(14.r),
          child: Container(
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xFFFFFCF8),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: _gold),
            ),
            child: image != null
                ? Stack(
              alignment: Alignment.center,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.file(image, width: double.infinity, fit: BoxFit.cover),
                ),
                Container(
                  padding: EdgeInsets.all(9.w),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: .55),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.edit_rounded, color: Colors.white, size: 19.sp),
                ),
                Positioned(
                  left: 9.w,
                  bottom: 8.h,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: .62),
                      borderRadius: BorderRadius.circular(7.r),
                    ),
                    child: Text(
                      controller.selectedVideoThumbnailName.value,
                      style: TextStyle(color: Colors.white, fontSize: 9.5.sp, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            )
                : Padding(
              padding: EdgeInsets.symmetric(vertical: 23.h, horizontal: 14.w),
              child: Column(
                children: [
                  Icon(Icons.add_photo_alternate_outlined, color: _brown, size: 32.sp),
                  SizedBox(height: 7.h),
                  Text(
                    'Choose video cover image',
                    style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w800, color: _ink),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    'Select an image, then crop it to 16:9',
                    style: TextStyle(fontSize: 10.5.sp, color: _muted),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (controller.isPickingVideoThumbnail.value) ...[
          SizedBox(height: 8.h),
          const LinearProgressIndicator(minHeight: 2),
        ],
      ],
    );
  }

  Widget _uploadedMaterialsCard() {
    if (controller.isLoadingMaterials.value) {
      return _surface(child: const Center(child: CircularProgressIndicator(strokeWidth: 2, color: _brown)));
    }
    if (controller.uploadedMaterials.isEmpty) {
      return _surface(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            child: Column(
              children: [
                Icon(Icons.folder_open_rounded, size: 31.sp, color: _gold),
                SizedBox(height: 6.h),
                Text(
                  controller.isSubjectWisePyq
                      ? 'No subject-wise PYQ papers uploaded for this subject yet.'
                      : 'No material uploaded for this chapter yet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11.sp, color: _muted),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return _surface(
      child: Column(
        children: controller.uploadedMaterials.map((material) {
          final String type = StudyMaterialController.materialTypes[
          (material['materialType'] ?? '').toString()] ??
              'Study Material';
          final bool published = material['isPublished'] == true;
          final bool subjectWise = material['materialScope'] == 'subject';
          final String topic = subjectWise
              ? 'Subject-wise • ${material['paperYear'] ?? 'Year not set'}'
              : (material['topicTitle'] ?? 'Chapter-level material').toString();
          final String format = (material['contentFormat'] ?? '').toString();
          return Container(
            margin: EdgeInsets.only(bottom: 8.h),
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFCF8),
              borderRadius: BorderRadius.circular(13.r),
              border: Border.all(color: _border),
            ),
            child: Row(
              children: [
                Container(
                  width: 39.w,
                  height: 39.w,
                  decoration: BoxDecoration(color: const Color(0xFFF0E5D8), borderRadius: BorderRadius.circular(11.r)),
                  child: (material['materialType'] == 'videos' &&
                      (material['thumbnailUrl'] ?? '').toString().isNotEmpty)
                      ? ClipRRect(
                    borderRadius: BorderRadius.circular(11.r),
                    child: Image.network(
                      material['thumbnailUrl'].toString(),
                      width: 39.w,
                      height: 39.w,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.play_circle_outline_rounded,
                        color: _brown,
                        size: 21.sp,
                      ),
                    ),
                  )
                      : Icon(_materialIcon((material['materialType'] ?? '').toString()), color: _brown, size: 21.sp),
                ),
                SizedBox(width: 9.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text((material['title'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w800, color: _ink)),
                      SizedBox(height: 3.h),
                      Text('$type • $topic • ${format.toUpperCase()}', maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 10.sp, color: _muted, height: 1.3)),
                      SizedBox(height: 4.h),
                      Text(published ? 'Published' : 'Draft', style: TextStyle(fontSize: 10.sp, color: published ? Colors.green.shade700 : _brown, fontWeight: FontWeight.w700)),
                      SizedBox(height: 2.h),
                      Text(
                        '${material['showOnHome'] == false ? 'Hidden from Home' : 'On Home'} • Priority ${material['homeOrder'] ?? 1}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 9.5.sp, color: _muted),
                      ),
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.scale(
                      scale: .78,
                      child: Switch(
                        value: published,
                        activeColor: _brown,
                        onChanged: (value) => controller.togglePublished(material, value),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Edit material and Home priority',
                      onPressed: () => _editMaterialDialog(material),
                      icon: Icon(Icons.edit_outlined, size: 18.sp, color: _brown),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _confirmDelete(material),
                      icon: Icon(Icons.delete_outline_rounded, size: 19.sp, color: Colors.red.shade400),
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Map<String, dynamic>? _findRecord(
      List<Map<String, dynamic>> records,
      String? id,
      ) {
    if (id == null || id.isEmpty) return null;
    for (final record in records) {
      if ((record['id'] ?? '').toString() == id) return record;
    }
    return null;
  }

  Widget _courseManagementRow(Map<String, dynamic> course) {
    final int order = course['homeOrder'] is num
        ? (course['homeOrder'] as num).toInt()
        : 1;
    final bool showOnHome = course['showOnHome'] != false;
    return Container(
      margin: EdgeInsets.only(bottom: 7.h),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF8),
        borderRadius: BorderRadius.circular(11.r),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (course['title'] ?? 'Course').toString(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w800, color: _ink),
                ),
                SizedBox(height: 2.h),
                Text(
                  '${showOnHome ? 'Visible on Home' : 'Hidden from Home'} • Priority $order',
                  style: TextStyle(fontSize: 9.5.sp, color: _muted),
                ),
              ],
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Edit course and Home priority',
            onPressed: () => _editCourseDialog(course),
            icon: Icon(Icons.edit_outlined, color: _brown, size: 19.sp),
          ),
        ],
      ),
    );
  }

  Widget _editStructureAction({required String label, required VoidCallback onTap}) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton.icon(
        onPressed: onTap,
        icon: Icon(Icons.edit_outlined, size: 15.sp),
        label: Text(label, style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w700)),
        style: TextButton.styleFrom(
          foregroundColor: _brown,
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
        ),
      ),
    );
  }

  Future<void> _editCourseDialog(Map<String, dynamic> course) async {
    await _editRecordDialog(
      dialogTitle: 'Edit course',
      initialName: (course['title'] ?? '').toString(),
      initialDescription: (course['description'] ?? '').toString(),
      includeDescription: true,
      includeHomeSettings: true,
      initialShowOnHome: course['showOnHome'] != false,
      initialHomeOrder: _intValue(course['homeOrder'], 1),
      onSave: (name, description, sortOrder, showOnHome, homeOrder, extra) =>
          controller.editCourse(
            course,
            title: name,
            description: description,
            showOnHome: showOnHome,
            homeOrder: homeOrder,
          ),
    );
  }

  Future<void> _editSubjectDialog(Map<String, dynamic> subject) async {
    await _editRecordDialog(
      dialogTitle: 'Edit subject',
      initialName: (subject['title'] ?? '').toString(),
      includeSortOrder: true,
      initialSortOrder: _intValue(subject['sortOrder'], 1),
      includeHomeSettings: true,
      initialShowOnHome: subject['showOnHome'] != false,
      initialHomeOrder: _intValue(subject['homeOrder'], 1),
      onSave: (name, description, sortOrder, showOnHome, homeOrder, extra) =>
          controller.editSubject(
            subject,
            title: name,
            sortOrder: sortOrder,
            showOnHome: showOnHome,
            homeOrder: homeOrder,
          ),
    );
  }

  Future<void> _editChapterDialog(Map<String, dynamic> chapter) async {
    await _editRecordDialog(
      dialogTitle: 'Edit chapter',
      initialName: (chapter['title'] ?? '').toString(),
      includeSortOrder: true,
      initialSortOrder: _intValue(chapter['sortOrder'], 1),
      onSave: (name, description, sortOrder, showOnHome, homeOrder, extra) =>
          controller.editChapter(
            chapter,
            title: name,
            sortOrder: sortOrder,
          ),
    );
  }

  Future<void> _editTopicDialog(Map<String, dynamic> topic) async {
    await _editRecordDialog(
      dialogTitle: 'Edit topic',
      initialName: (topic['title'] ?? '').toString(),
      includeSortOrder: true,
      initialSortOrder: _intValue(topic['sortOrder'], 1),
      onSave: (name, description, sortOrder, showOnHome, homeOrder, extra) =>
          controller.editTopic(
            topic,
            title: name,
            sortOrder: sortOrder,
          ),
    );
  }

  Future<void> _editMaterialDialog(Map<String, dynamic> material) async {
    await _editRecordDialog(
      dialogTitle: 'Edit study material',
      initialName: (material['title'] ?? '').toString(),
      initialDescription: (material['description'] ?? '').toString(),
      includeDescription: true,
      includeHomeSettings: true,
      initialShowOnHome: material['showOnHome'] != false,
      initialHomeOrder: _intValue(material['homeOrder'], 1),
      extraFieldLabel: (material['materialType'] ?? '') == 'videos' &&
          (material['contentFormat'] ?? '') == 'video_url'
          ? 'Video URL'
          : null,
      initialExtraField: (material['videoUrl'] ?? '').toString(),
      onSave: (name, description, sortOrder, showOnHome, homeOrder, extra) =>
          controller.editMaterial(
            material,
            title: name,
            description: description,
            showOnHome: showOnHome,
            homeOrder: homeOrder,
            videoUrl: extra,
          ),
    );
  }

  int _intValue(dynamic value, int fallback) =>
      value is num ? value.toInt() : int.tryParse('$value') ?? fallback;

  Future<void> _editRecordDialog({
    required String dialogTitle,
    required String initialName,
    String initialDescription = '',
    bool includeDescription = false,
    bool includeSortOrder = false,
    int initialSortOrder = 1,
    bool includeHomeSettings = false,
    bool initialShowOnHome = true,
    int initialHomeOrder = 1,
    String? extraFieldLabel,
    String initialExtraField = '',
    required Future<bool> Function(
        String name,
        String description,
        int sortOrder,
        bool showOnHome,
        int homeOrder,
        String? extraField,
        ) onSave,
  }) async {
    await Get.dialog<void>(
      _EditStudyRecordDialog(
        dialogTitle: dialogTitle,
        initialName: initialName,
        initialDescription: initialDescription,
        includeDescription: includeDescription,
        includeSortOrder: includeSortOrder,
        initialSortOrder: initialSortOrder,
        includeHomeSettings: includeHomeSettings,
        initialShowOnHome: initialShowOnHome,
        initialHomeOrder: initialHomeOrder,
        extraFieldLabel: extraFieldLabel,
        initialExtraField: initialExtraField,
        inputDecoration: _inputDecoration,
        onSave: onSave,
      ),
      barrierDismissible: false,
    );
  }

  void _confirmDelete(Map<String, dynamic> material) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete material?'),
        content: Text('This will delete "${material['title'] ?? 'this material'}" and its uploaded file, if any.'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteMaterial(material);
            },
            child: Text('Delete', style: TextStyle(color: Colors.red.shade700)),
          ),
        ],
      ),
    );
  }

  Widget _surface({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(13.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19.r),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(color: _brown.withValues(alpha: .045), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: child,
    );
  }

  Widget _label(String text) {
    return Text(text, style: _labelStyle());
  }

  TextStyle _labelStyle() => TextStyle(
    fontSize: 11.sp,
    letterSpacing: .65,
    fontWeight: FontWeight.w800,
    color: _muted,
  );

  InputDecoration _inputDecoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(fontSize: 11.sp, color: const Color(0xFFB1A69B)),
    filled: true,
    fillColor: const Color(0xFFFFFCF8),
    contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(11.r),
      borderSide: BorderSide(color: _border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(11.r),
      borderSide: BorderSide(color: _border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(11.r),
      borderSide: const BorderSide(color: _brown, width: 1.2),
    ),
  );

  Widget _primaryButton({
    required String label,
    required IconData icon,
    required bool isLoading,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 47.h,
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : onTap,
        icon: isLoading
            ? SizedBox(width: 15.w, height: 15.w, child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : Icon(icon, size: 18.sp),
        label: Text(label, style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w800)),
        style: ElevatedButton.styleFrom(
          backgroundColor: _brown,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13.r)),
        ),
      ),
    );
  }

  Widget _secondaryButton({
    required String label,
    required IconData icon,
    required bool isLoading,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 43.h,
      child: OutlinedButton.icon(
        onPressed: isLoading ? null : onTap,
        icon: Icon(icon, size: 17.sp),
        label: Text(label, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w800)),
        style: OutlinedButton.styleFrom(
          foregroundColor: _brown,
          side: BorderSide(color: _gold),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        ),
      ),
    );
  }

  Widget _selectedPathChip({required IconData icon, required String label}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF4EBDD),
        borderRadius: BorderRadius.circular(30.r),
        border: Border.all(color: const Color(0xFFE4D4BE)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14.sp, color: _brown),
          SizedBox(width: 6.w),
          Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.sp, color: _brown, fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }

  IconData _materialIcon(String type) {
    switch (type) {
      case 'summary':
        return Icons.summarize_rounded;
      case 'important_questions':
      case 'mcq':
        return Icons.quiz_rounded;
      case 'videos':
        return Icons.play_circle_fill_rounded;
      case 'pyq':
        return Icons.history_edu_rounded;
      default:
        return Icons.menu_book_rounded;
    }
  }
}

/// Owns edit-dialog text controllers for the full lifetime of the dialog route.
/// Get.dialog can complete before its reverse transition has finished, so these
/// controllers must not be disposed immediately after awaiting Get.dialog.
class _EditStudyRecordDialog extends StatefulWidget {
  const _EditStudyRecordDialog({
    required this.dialogTitle,
    required this.initialName,
    required this.initialDescription,
    required this.includeDescription,
    required this.includeSortOrder,
    required this.initialSortOrder,
    required this.includeHomeSettings,
    required this.initialShowOnHome,
    required this.initialHomeOrder,
    required this.extraFieldLabel,
    required this.initialExtraField,
    required this.inputDecoration,
    required this.onSave,
  });

  final String dialogTitle;
  final String initialName;
  final String initialDescription;
  final bool includeDescription;
  final bool includeSortOrder;
  final int initialSortOrder;
  final bool includeHomeSettings;
  final bool initialShowOnHome;
  final int initialHomeOrder;
  final String? extraFieldLabel;
  final String initialExtraField;
  final InputDecoration Function(String) inputDecoration;
  final Future<bool> Function(
      String name,
      String description,
      int sortOrder,
      bool showOnHome,
      int homeOrder,
      String? extraField,
      ) onSave;

  @override
  State<_EditStudyRecordDialog> createState() =>
      _EditStudyRecordDialogState();
}

class _EditStudyRecordDialogState extends State<_EditStudyRecordDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _sortOrderController;
  late final TextEditingController _homeOrderController;
  late final TextEditingController _extraController;
  late final RxBool _showOnHome;
  late final RxBool _saving;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _descriptionController =
        TextEditingController(text: widget.initialDescription);
    _sortOrderController =
        TextEditingController(text: widget.initialSortOrder.toString());
    _homeOrderController =
        TextEditingController(text: widget.initialHomeOrder.toString());
    _extraController = TextEditingController(text: widget.initialExtraField);
    _showOnHome = widget.initialShowOnHome.obs;
    _saving = false.obs;
  }

  @override
  void dispose() {
    // The dialog State is disposed when its route has fully left the overlay.
    _nameController.dispose();
    _descriptionController.dispose();
    _sortOrderController.dispose();
    _homeOrderController.dispose();
    _extraController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving.value) return;

    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      Get.snackbar('Name required', 'Enter a name before saving.');
      return;
    }

    final int sortOrder = int.tryParse(_sortOrderController.text.trim()) ??
        widget.initialSortOrder;
    final int homeOrder = int.tryParse(_homeOrderController.text.trim()) ??
        widget.initialHomeOrder;

    if ((widget.includeSortOrder && sortOrder < 1) ||
        (widget.includeHomeSettings && homeOrder < 1)) {
      Get.snackbar('Invalid priority', 'Order must be 1 or greater.');
      return;
    }

    _saving.value = true;
    try {
      final bool saved = await widget.onSave(
        name,
        _descriptionController.text,
        sortOrder,
        _showOnHome.value,
        homeOrder,
        widget.extraFieldLabel == null
            ? null
            : _extraController.text.trim(),
      );

      if (!mounted) return;
      _saving.value = false;
      if (saved) Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      _saving.value = false;
      Get.snackbar(
        'Could not save changes',
        error.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.dialogTitle,
        style: TextStyle(
          fontSize: 17.sp,
          fontWeight: FontWeight.w800,
          color: StudyMaterialView._ink,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: widget.inputDecoration('Name'),
            ),
            if (widget.includeDescription) ...[
              SizedBox(height: 9.h),
              TextField(
                controller: _descriptionController,
                minLines: 2,
                maxLines: 4,
                decoration:
                widget.inputDecoration('Description (optional)'),
              ),
            ],
            if (widget.extraFieldLabel != null) ...[
              SizedBox(height: 9.h),
              TextField(
                controller: _extraController,
                keyboardType: TextInputType.url,
                decoration:
                widget.inputDecoration(widget.extraFieldLabel!),
              ),
            ],
            if (widget.includeSortOrder) ...[
              SizedBox(height: 9.h),
              TextField(
                controller: _sortOrderController,
                keyboardType: TextInputType.number,
                decoration:
                widget.inputDecoration('Structure order (1 = first)'),
              ),
            ],
            if (widget.includeHomeSettings) ...[
              SizedBox(height: 8.h),
              Obx(
                    () => SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: _showOnHome.value,
                  activeColor: StudyMaterialView._brown,
                  title: Text(
                    'Show on Home Screen',
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: StudyMaterialView._ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    'Controls Home Screen visibility.',
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: StudyMaterialView._muted,
                    ),
                  ),
                  onChanged: (value) => _showOnHome.value = value,
                ),
              ),
              TextField(
                controller: _homeOrderController,
                keyboardType: TextInputType.number,
                decoration:
                widget.inputDecoration('Home priority (1 = first)'),
              ),
            ],
          ],
        ),
      ),
      actions: [
        Obx(
              () => TextButton(
            onPressed: _saving.value
                ? null
                : () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ),
        Obx(
              () => TextButton(
            onPressed: _saving.value ? null : _save,
            child: _saving.value
                ? SizedBox(
              width: 16.w,
              height: 16.w,
              child: const CircularProgressIndicator(strokeWidth: 2),
            )
                : const Text('Save changes'),
          ),
        ),
      ],
    );
  }
}
