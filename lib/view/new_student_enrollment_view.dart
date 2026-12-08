
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/new_student_enrollemnt_controller.dart';
import 'new_student_enroll_sucsess_view.dart';



class StudentEnrollmentFormScreen extends StatelessWidget {
  StudentEnrollmentFormScreen({super.key});

  final StudentEnrollmentController c = Get.put(StudentEnrollmentController());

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
        'Enroll Student',
        style: TextStyle(
          fontSize: 19.sp,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
      ),
    ),
    body: Obx(
          () => Stack(
        children: [
          Form(
            key: c.formKey,
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 30.h),
              children: [
                _intro(),
                SizedBox(height: 20.h),
                _section(
                  'Select Centre',
                  'Choose where the student will study',
                ),
                DropdownButtonFormField<String>(
                  value: c.selectedCentreId.value,
                  isExpanded: true,
                  decoration: _decoration('Centre'),
                  items: c.centres.map((doc) {
                    final d = doc.data();
                    final name = (d['name'] ?? 'Unnamed centre').toString();
                    final area = (d['area'] ?? '').toString();
                    return DropdownMenuItem(
                      value: doc.id,
                      child: Text(
                        area.isEmpty ? name : '$name • $area',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: c.selectCentre,
                  validator: (v) => v == null ? 'Select a centre' : null,
                ),
                if (c.isLoadingCentre.value)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(
                      child: CircularProgressIndicator(color: brown),
                    ),
                  ),
                SizedBox(height: 20.h),
                _section('Student Details', 'Essential contact information'),
                _field(c.studentName, 'Student full name', required: true),
                _field(
                  c.studentPhone,
                  'Student contact number',
                  required: true,
                  keyboard: TextInputType.phone,
                  validator: _phoneValidator,
                ),
                _field(
                  c.parentPhone,
                  'Parent / guardian contact number',
                  required: true,
                  keyboard: TextInputType.text,
                  validator: _phoneValidator,
                ),
                _field(c.address, 'Address (optional)', maxLines: 2),
                SizedBox(height: 10.h),
                _section(
                  'Academic Details',
                  'Select class, subjects, batch and faculty',
                ),
                DropdownButtonFormField<String>(
                  value: c.selectedClass.value,
                  isExpanded: true,
                  decoration: _decoration('Class'),
                  items: StudentEnrollmentController.classOptions
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: c.selectedCentre.value == null
                      ? null
                      : c.chooseClass,
                  validator: (v) => v == null ? 'Select a class' : null,
                ),
                if (c.needsStream) ...[
                  SizedBox(height: 12.h),
                  DropdownButtonFormField<String>(
                    value: c.selectedStream.value,
                    isExpanded: true,
                    decoration: _decoration('Stream'),
                    items: StudentEnrollmentController.streamOptions
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: c.chooseStream,
                    validator: (v) =>
                    c.needsStream && v == null ? 'Select a stream' : null,
                  ),
                ],
                SizedBox(height: 14.h),
                Text('Subjects', style: _labelStyle()),
                SizedBox(height: 7.h),
                if (c.selectedCentre.value == null ||
                    c.selectedClass.value == null)
                  _notice('Select a centre and class first.')
                else if (c.availableSubjects.isEmpty)
                  _notice(
                    'No matching subjects found for this class/stream at this centre.',
                  )
                else
                  Wrap(
                    spacing: 7.w,
                    runSpacing: 7.h,
                    children: c.availableSubjects.map((s) {
                      final selected = c.selectedSubjects.contains(s);
                      return FilterChip(
                        label: Text(s),
                        selected: selected,
                        onSelected: (v) => c.toggleSubject(s, v),
                        selectedColor: brown,
                        checkmarkColor: Colors.white,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          fontSize: 11.sp,
                          color: selected ? Colors.white : ink,
                        ),
                        side: BorderSide(color: selected ? brown : border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22.r),
                        ),
                      );
                    }).toList(),
                  ),
                SizedBox(height: 14.h),
                DropdownButtonFormField<String>(
                  value: c.selectedBatchName.value,
                  isExpanded: true,
                  decoration: _decoration('Batch'),
                  items: c.batches.map((b) {
                    final name = (b['name'] ?? 'Unnamed batch').toString();
                    final fee = b['monthlyFee'];
                    return DropdownMenuItem(
                      value: name,
                      child: Text(
                        fee == null ? name : '$name • ₹$fee/month',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: c.batches.isEmpty ? null : c.chooseBatch,
                  validator: (v) =>
                  v == null ? 'Select a matching batch' : null,
                ),
                if (c.selectedBatch != null) ...[
                  SizedBox(height: 9.h),
                  Container(
                    padding: EdgeInsets.all(13.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0E7DC),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: border),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.schedule_rounded, color: brown, size: 21.sp),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Selected batch timing',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: muted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                (c.selectedBatch?['timing'] ?? '')
                                    .toString()
                                    .trim()
                                    .isEmpty
                                    ? 'Timing not added for this batch'
                                    : c.selectedBatch!['timing'].toString(),
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: ink,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (_batchDaysText(c.selectedBatch?['days']).isNotEmpty) ...[
                                SizedBox(height: 3.h),
                                Text(
                                  _batchDaysText(c.selectedBatch?['days']),
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: muted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (c.selectedCentre.value != null &&
                    c.selectedClass.value != null &&
                    c.batches.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 6.h),
                    child: Text(
                      'No batch matches this selection. Check the centre batch settings.',
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 11.sp,
                      ),
                    ),
                  ),
                if (c.selectedBatch != null) ...[
                  SizedBox(height: 12.h),
                  _section(
                    'Discount Voucher',
                    'Apply an active fixed-amount coupon to this batch fee',
                  ),
                  DropdownButtonFormField<String>(
                    value: c.selectedVoucherId.value,
                    isExpanded: true,
                    decoration: _decoration('Select coupon (optional)'),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('No discount'),
                      ),
                      ...c.activeVouchers.map((doc) {
                        final data = doc.data();
                        final name = (data['name'] ?? 'Discount voucher').toString();
                        final rawAmount = data['amount'];
                        final amount = rawAmount is num
                            ? rawAmount.toDouble()
                            : double.tryParse(rawAmount?.toString() ?? '') ?? 0;
                        return DropdownMenuItem<String>(
                          value: doc.id,
                          child: Text(
                            '$name • ₹${amount.toStringAsFixed(0)} off',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }),
                    ],
                    onChanged: c.chooseVoucher,
                  ),
                  SizedBox(height: 9.h),
                  Container(
                    padding: EdgeInsets.all(13.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0E7DC),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: border),
                    ),
                    child: Column(
                      children: [
                        _feeSummaryRow('Original batch fee', c.originalBatchFee),
                        if (c.selectedVoucherId.value != null) ...[
                          SizedBox(height: 7.h),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Voucher discount',
                                  style: TextStyle(fontSize: 12.sp, color: muted),
                                ),
                              ),
                              Text(
                                '− ₹${c.selectedDiscount.toStringAsFixed(2).replaceFirst(RegExp(r'\.00$'), '')}',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.green.shade700,
                                ),
                              ),
                            ],
                          ),
                        ],
                        SizedBox(height: 7.h),
                        Divider(height: 1.h, color: border),
                        SizedBox(height: 7.h),
                        _feeSummaryRow('Final monthly fee', c.finalMonthlyFee, bold: true),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: 12.h),
                DropdownButtonFormField<int>(
                  value: c.selectedFacultyIndex.value,
                  isExpanded: true,
                  decoration: _decoration('Faculty / teacher'),
                  items: c.faculty.asMap().entries.map((entry) {
                    final m = entry.value;
                    final name = (m['name'] ?? 'Faculty').toString();
                    final role = (m['designation'] ?? '').toString();
                    return DropdownMenuItem(
                      value: entry.key,
                      child: Text(
                        role.isEmpty ? name : '$name • $role',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: c.faculty.isEmpty
                      ? null
                      : (v) => c.selectedFacultyIndex.value = v,
                  validator: (v) => c.faculty.isEmpty || v != null
                      ? null
                      : 'Select a faculty member',
                ),
                if (c.selectedCentre.value != null && c.faculty.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 6.h),
                    child: Text(
                      'No faculty matches the selected subjects. Check faculty subjects in the centre profile.',
                      style: TextStyle(color: muted, fontSize: 11.sp),
                    ),
                  ),
                SizedBox(height: 20.h),
                _section(
                  'Initial Fee',
                  'If unpaid, record the payment later from Enrolled Students',
                ),
                _field(
                  c.monthlyFee,
                  'Monthly fee (₹)',
                  required: true,
                  keyboard: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  readOnly: true,
                  validator: (v) {
                    final amount = double.tryParse((v ?? '').trim());
                    return amount == null || amount < 0
                        ? 'Select a batch with a valid monthly fee'
                        : null;
                  },
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15.r),
                    border: Border.all(color: border),
                  ),
                  child: SwitchListTile.adaptive(
                    value: c.isInitialFeePaid.value,
                    activeColor: brown,
                    onChanged: (v) {
                      c.isInitialFeePaid.value = v;
                      if (!v) c.initialPaymentAmount.clear();
                    },
                    title: Text(
                      'Initial month fee paid',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      c.isInitialFeePaid.value
                          ? 'Enter the amount received below.'
                          : 'Student can be enrolled with fee unpaid.',
                      style: TextStyle(fontSize: 11.sp, color: muted),
                    ),
                  ),
                ),
                if (c.isInitialFeePaid.value) ...[
                  SizedBox(height: 10.h),
                  _field(
                    c.initialPaymentAmount,
                    'Amount received (₹)',
                    required: true,
                    keyboard: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (v) {
                      if (!c.isInitialFeePaid.value) return null;
                      final amount = double.tryParse((v ?? '').trim());
                      return amount == null || amount <= 0
                          ? 'Enter amount received'
                          : null;
                    },
                  ),
                ],
                if (c.errorMessage.value.isNotEmpty)
                  Container(
                    margin: EdgeInsets.only(top: 10.h),
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEDEA),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      c.errorMessage.value,
                      style: TextStyle(
                        color: Colors.red.shade800,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (c.isSubmitting.value)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black.withValues(alpha: 0.18),
                child: const Center(
                  child: CircularProgressIndicator(color: brown),
                ),
              ),
            ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 18.h),
      child: Obx(
            () => SizedBox(
          height: 54.h,
          child: ElevatedButton(
            onPressed: c.isSubmitting.value
                ? null
                : () async {
              final id = await c.submitEnrollment();
              if (id != null) {
                Get.to(
                      () => StudentEnrollmentSuccessScreen(
                    studentId: id,
                    studentName: c.studentName.text.trim(),
                    studentPhone: c.studentPhone.text.trim(),
                    parentPhone: c.parentPhone.text.trim(),
                    centreName: (c.selectedCentre.value?['name'] ?? '')
                        .toString(),
                    className: c.selectedClass.value ?? '',
                    monthlyFee: c.monthlyFee.text.trim(),
                    feeStatus: c.isInitialFeePaid.value
                        ? 'Paid'
                        : 'Unpaid',
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: brown,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15.r),
              ),
            ),
            child: Text(
              c.isSubmitting.value ? 'Enrolling…' : 'Enroll Student',
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ),
    ),
  );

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
                'Enroll a new student',
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                'Choose a centre, assign a batch and keep monthly fees organised.',
                style: TextStyle(
                  fontSize: 11.5.sp,
                  height: 1.4,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
        Icon(Icons.school_rounded, size: 40.sp, color: const Color(0xFFF1D3AE)),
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

  Widget _feeSummaryRow(String label, double amount, {bool bold = false}) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: ink,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
      ),
      Text(
        '₹${amount.toStringAsFixed(2).replaceFirst(RegExp(r'\.00$'), '')}',
        style: TextStyle(
          fontSize: 13.sp,
          color: ink,
          fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
        ),
      ),
    ],
  );

  Widget _field(
      TextEditingController controller,
      String label, {
        bool required = false,
        int maxLines = 1,
        TextInputType? keyboard,
        String? Function(String?)? validator,
        bool readOnly = false,
      }) => Padding(
    padding: EdgeInsets.only(bottom: 10.h),
    child: TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboard,
      readOnly: readOnly,
      textCapitalization: TextCapitalization.words,
      validator:
      validator ??
          (required
              ? (v) => v == null || v.trim().isEmpty ? 'Required' : null
              : null),
      style: TextStyle(fontSize: 13.sp, color: ink),
      decoration: _decoration(label),
    ),
  );

  InputDecoration _decoration(String label) => InputDecoration(
    labelText: label,
    filled: true,
    fillColor: Colors.white,
    labelStyle: TextStyle(fontSize: 12.sp, color: muted),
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
  );

  TextStyle _labelStyle() =>
      TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: ink);

  Widget _notice(String text) => Container(
    padding: EdgeInsets.all(12.w),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12.r),
      border: Border.all(color: border),
    ),
    child: Text(
      text,
      style: TextStyle(color: muted, fontSize: 12.sp),
    ),
  );


  // Firestore batch 'days' may be saved as a List or as a String.
  // Handle both formats safely to avoid a String-to-List cast exception.
  String _batchDaysText(dynamic value) {
    if (value == null) return '';

    if (value is List) {
      return value
          .map((day) => day.toString().trim())
          .where((day) => day.isNotEmpty)
          .join(', ');
    }

    if (value is String) {
      final text = value.trim();
      if (text.isEmpty) return '';

      // Also support comma-separated days such as "Monday, Wednesday, Friday".
      return text
          .split(',')
          .map((day) => day.trim())
          .where((day) => day.isNotEmpty)
          .join(', ');
    }

    return value.toString().trim();
  }

  String? _phoneValidator(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    return digits.length < 10 || digits.length > 13
        ? 'Enter a valid contact number'
        : null;
  }
}

