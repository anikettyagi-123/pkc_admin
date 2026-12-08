

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/active_student_controller.dart';
import '../firebase/active_student_firebase.dart';

class EnrolledStudentDetailsView extends StatefulWidget {
  const EnrolledStudentDetailsView({super.key, required this.studentDocId});

  final String studentDocId;

  @override
  State<EnrolledStudentDetailsView> createState() =>
      _EnrolledStudentDetailsViewState();
}

class _EnrolledStudentDetailsViewState
    extends State<EnrolledStudentDetailsView> {
  late final StudentFeeController feeController;
  late final StudentAttendanceController attendanceController;
  late final EnrolledStudentsFirebase service;

  String get _attendanceTag => 'attendance_${widget.studentDocId}';
  static const bg = Color(0xFFF8F5F0);
  static const ink = Color(0xFF30251E);
  static const brown = Color(0xFF704321);
  static const muted = Color(0xFF87796D);
  static const line = Color(0xFFE8DDD1);

  @override
  void initState() {
    super.initState();
    feeController = Get.put(
      StudentFeeController(studentDocId: widget.studentDocId),
      tag: widget.studentDocId,
    );
    attendanceController = Get.put(
      StudentAttendanceController(studentDocId: widget.studentDocId),
      tag: _attendanceTag,
    );
    service = EnrolledStudentsFirebase();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      service.refreshFeePeriods(widget.studentDocId).catchError((_) {});
    });
  }

  @override
  void dispose() {
    if (Get.isRegistered<StudentFeeController>(tag: widget.studentDocId)) {
      Get.delete<StudentFeeController>(tag: widget.studentDocId);
    }
    if (Get.isRegistered<StudentAttendanceController>(tag: _attendanceTag)) {
      Get.delete<StudentAttendanceController>(tag: _attendanceTag);
    }
    super.dispose();
  }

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
        'Student Details',
        style: TextStyle(
          color: ink,
          fontWeight: FontWeight.w800,
          fontSize: 18.sp,
        ),
      ),
    ),
    body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: service.watchStudent(widget.studentDocId),
      builder: (context, snapshot) {
        if (snapshot.hasError)
          return Center(
            child: Text(
              'Could not load student details.',
              style: TextStyle(color: ink, fontSize: 13.sp),
            ),
          );
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator(color: brown));
        if (!snapshot.data!.exists)
          return const Center(child: Text('Student record not found.'));
        final d = snapshot.data!.data() ?? <String, dynamic>{};
        final name = (d['fullName'] ?? d['studentName'] ?? 'Student')
            .toString();
        final studentId = (d['studentId'] ?? widget.studentDocId).toString();
        final monthly = _number(d['monthlyFee']);
        final periods = _periods(d, monthly);
        final totalOutstanding = periods.fold<double>(
          0,
              (sum, p) =>
          sum +
              (_number(p['amountDue']) - _number(p['amountPaid']))
                  .clamp(0, double.infinity)
                  .toDouble(),
        );
        final advance = _number(d['advanceCredit']);
        return ListView(
          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 28.h),
          children: [
            Container(
              padding: EdgeInsets.all(17.w),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF79502F), Color(0xFF4D3020)],
                ),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                children: [
                  Container(
                    width: 54.w,
                    height: 54.w,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .15),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Center(
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : 'S',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          studentId,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11.sp,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          '${d['className'] ?? ''} • ${d['centreName'] ?? ''}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 14.h),
            _studentInformationHeader(d),
            _infoCard([
              _info(
                'Student phone',
                (d['studentPhone'] ?? '').toString(),
                Icons.phone_rounded,
              ),
              _info(
                'Parent / guardian',
                (d['parentPhone'] ?? '').toString(),
                Icons.contact_phone_rounded,
              ),
              _info(
                'Address',
                (d['address'] ?? 'Not provided').toString(),
                Icons.location_on_outlined,
              ),
              _info(
                'Centre',
                '${d['centreName'] ?? '—'}${(d['centreArea'] ?? '').toString().isEmpty ? '' : ' • ${d['centreArea']}'}',
                Icons.apartment_rounded,
              ),
              _info(
                'Class / stream',
                '${d['className'] ?? '—'}${(d['stream'] ?? '').toString().isEmpty ? '' : ' • ${d['stream']}'}',
                Icons.school_rounded,
              ),
              _info(
                'Subjects',
                _stringList(d['subjects']),
                Icons.menu_book_rounded,
              ),
              _info(
                'Batch',
                (d['batchName'] ?? d['batch'] ?? '—').toString(),
                Icons.schedule_rounded,
              ),
              _info(
                'Faculty',
                (d['facultyName'] ??
                    (d['faculty'] is Map ? d['faculty']['name'] : null) ??
                    '—')
                    .toString(),
                Icons.person_outline_rounded,
              ),
              _info(
                'Enrolled on',
                _formatDate(_date(d['enrollmentDate'])),
                Icons.event_available_rounded,
              ),
            ]),
            SizedBox(height: 18.h),
            _attendanceCalendar(),
            SizedBox(height: 18.h),
            _section('Fee overview'),
            Container(
              padding: EdgeInsets.all(15.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17.r),
                border: Border.all(color: line),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _metric('Monthly fee', monthly)),
                      Expanded(
                        child: _metric(
                          'Outstanding',
                          totalOutstanding,
                          color: totalOutstanding > 0
                              ? const Color(0xFFB54708)
                              : const Color(0xFF267647),
                        ),
                      ),
                      Expanded(
                        child: _metric(
                          'Advance credit',
                          advance,
                          color: const Color(0xFF267647),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Payments are applied to the oldest outstanding month first. Extra money is carried forward to upcoming fee periods.',
                      style: TextStyle(
                        color: muted,
                        fontSize: 11.sp,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 18.h),
            _section('Record a payment'),
            Container(
              padding: EdgeInsets.all(14.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17.r),
                border: Border.all(color: line),
              ),
              child: Obx(
                    () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: feeController.amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: _decoration('Amount received (₹)').copyWith(
                        prefixIcon: const Icon(Icons.currency_rupee_rounded),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    DropdownButtonFormField<String>(
                      value: feeController.selectedMethod.value,
                      decoration: _decoration('Payment method'),
                      items:
                      const [
                        'Cash',
                        'UPI',
                        'Bank transfer',
                        'Card',
                        'Other',
                      ]
                          .map(
                            (m) =>
                            DropdownMenuItem(value: m, child: Text(m)),
                      )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) feeController.selectedMethod.value = v;
                      },
                    ),
                    SizedBox(height: 10.h),
                    TextField(
                      controller: feeController.noteController,
                      maxLines: 2,
                      decoration: _decoration(
                        'Note / transaction reference (optional)',
                      ),
                    ),
                    if (feeController.errorMessage.value.isNotEmpty) ...[
                      SizedBox(height: 8.h),
                      Text(
                        feeController.errorMessage.value,
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 11.sp,
                        ),
                      ),
                    ],
                    SizedBox(height: 12.h),
                    SizedBox(
                      width: double.infinity,
                      height: 48.h,
                      child: ElevatedButton.icon(
                        onPressed: feeController.isSaving.value
                            ? null
                            : feeController.recordPayment,
                        icon: feeController.isSaving.value
                            ? SizedBox(
                          width: 17.w,
                          height: 17.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : const Icon(Icons.payments_rounded),
                        label: Text(
                          feeController.isSaving.value
                              ? 'Saving payment…'
                              : 'Record payment',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: brown,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13.r),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 18.h),
            _section('Monthly fee periods'),
            if (periods.isEmpty)
              _infoCard([
                _info(
                  'Fee periods',
                  'No fee history has been created yet.',
                  Icons.info_outline_rounded,
                ),
              ])
            else
              ...periods.reversed.map((p) => _periodCard(p)),
            SizedBox(height: 18.h),
            _section('Payment history'),
            ..._payments(d).map((p) => _paymentCard(p)),
            if (_payments(d).isEmpty)
              _infoCard([
                _info(
                  'Payment history',
                  'No payments recorded yet.',
                  Icons.receipt_long_rounded,
                ),
              ]),
            SizedBox(height: 18.h),
          ],
        );
      },
    ),
  );

  Widget _studentInformationHeader(Map<String, dynamic> data) => Padding(
    padding: EdgeInsets.only(bottom: 9.h),
    child: Row(
      children: [
        Expanded(
          child: Text(
            'Student information',
            style: TextStyle(
              color: ink,
              fontWeight: FontWeight.w800,
              fontSize: 15.sp,
            ),
          ),
        ),
        TextButton.icon(
          onPressed: () => _showEditStudentInformation(data),
          icon: Icon(Icons.edit_rounded, size: 15.sp),
          label: Text('Edit', style: TextStyle(fontSize: 11.sp)),
          style: TextButton.styleFrom(
            foregroundColor: brown,
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      ],
    ),
  );

  void _showEditStudentInformation(Map<String, dynamic> data) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditStudentInformationSheet(
        studentDocId: widget.studentDocId,
        initialData: Map<String, dynamic>.from(data),
      ),
    );
  }

  Widget _attendanceCalendar() {
    return Obx(() {
      final selectedMonth = attendanceController.selectedMonth.value;
      final firstDay = DateTime(selectedMonth.year, selectedMonth.month, 1);
      final daysInMonth =
          DateTime(selectedMonth.year, selectedMonth.month + 1, 0).day;
      // Sunday-first calendar: Sunday = 0, Monday = 1, ... Saturday = 6.
      final leadingEmptyCells = firstDay.weekday % 7;
      final totalCells =
          ((leadingEmptyCells + daysInMonth + 6) ~/ 7) * 7;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _section('Attendance'),
          Container(
            padding: EdgeInsets.all(14.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(17.r),
              border: Border.all(color: line),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Previous month',
                      onPressed: attendanceController.previousMonth,
                      icon: Icon(
                        Icons.chevron_left_rounded,
                        color: brown,
                        size: 25.sp,
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          attendanceController.monthTitle,
                          style: TextStyle(
                            color: ink,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Next month',
                      onPressed: attendanceController.canGoToNextMonth
                          ? attendanceController.nextMonth
                          : null,
                      icon: Icon(
                        Icons.chevron_right_rounded,
                        color: attendanceController.canGoToNextMonth
                            ? brown
                            : muted.withValues(alpha: .35),
                        size: 25.sp,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Expanded(
                      child: _attendanceCount(
                        'Present',
                        attendanceController.presentCount,
                        const Color(0xFF267647),
                        const Color(0xFFE8F5E9),
                      ),
                    ),
                    SizedBox(width: 7.w),
                    Expanded(
                      child: _attendanceCount(
                        'Absent',
                        attendanceController.absentCount,
                        const Color(0xFFB42318),
                        const Color(0xFFFCE8E6),
                      ),
                    ),
                    SizedBox(width: 7.w),
                    Expanded(
                      child: _attendanceCount(
                        'Leave',
                        attendanceController.leaveCount,
                        const Color(0xFF9A6700),
                        const Color(0xFFFFF4D6),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14.h),
                Row(
                  children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                      .map(
                        (day) => Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: TextStyle(
                            color: muted,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  )
                      .toList(),
                ),
                SizedBox(height: 8.h),
                if (attendanceController.isLoading.value)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 22.h),
                    child: const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: brown,
                      ),
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: totalCells,
                    gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      crossAxisSpacing: 5.w,
                      mainAxisSpacing: 7.h,
                      childAspectRatio: .88,
                    ),
                    itemBuilder: (context, index) {
                      final dayNumber = index - leadingEmptyCells + 1;
                      if (dayNumber < 1 || dayNumber > daysInMonth) {
                        return const SizedBox.shrink();
                      }

                      final date = DateTime(
                        selectedMonth.year,
                        selectedMonth.month,
                        dayNumber,
                      );
                      final status = attendanceController.statusFor(date);
                      final isFuture =
                      attendanceController.isFutureDate(date);
                      final now = DateTime.now();
                      final isToday = date.year == now.year &&
                          date.month == now.month &&
                          date.day == now.day;
                      final isSaving = attendanceController.savingDateKey.value ==
                          attendanceController.dateKey(date);
                      final statusColor = _attendanceStatusColor(status);
                      final backgroundColor = status == null
                          ? const Color(0xFFFAF7F3)
                          : statusColor.withValues(alpha: .12);

                      return InkWell(
                        onTap: isFuture || attendanceController.isSaving.value
                            ? null
                            : () => _showAttendanceOptions(date),
                        borderRadius: BorderRadius.circular(10.r),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          decoration: BoxDecoration(
                            color: isFuture
                                ? const Color(0xFFF7F5F2)
                                : backgroundColor,
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(
                              color: status != null
                                  ? statusColor.withValues(alpha: .55)
                                  : isToday
                                  ? brown
                                  : line,
                              width: isToday || status != null ? 1.2 : .8,
                            ),
                          ),
                          child: Center(
                            child: isSaving
                                ? SizedBox(
                              width: 13.w,
                              height: 13.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 1.7,
                                color: brown,
                              ),
                            )
                                : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '$dayNumber',
                                  style: TextStyle(
                                    color: isFuture
                                        ? muted.withValues(alpha: .45)
                                        : status == null
                                        ? ink
                                        : statusColor,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (status != null) ...[
                                  SizedBox(height: 2.h),
                                  Container(
                                    width: 5.w,
                                    height: 5.w,
                                    decoration: BoxDecoration(
                                      color: statusColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                if (attendanceController.errorMessage.value.isNotEmpty) ...[
                  SizedBox(height: 9.h),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      attendanceController.errorMessage.value,
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 10.sp,
                      ),
                    ),
                  ),
                ],
                SizedBox(height: 12.h),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 13.w,
                  runSpacing: 7.h,
                  children: [
                    _attendanceLegend(
                      'Present',
                      const Color(0xFF267647),
                    ),
                    _attendanceLegend(
                      'Absent',
                      const Color(0xFFB42318),
                    ),
                    _attendanceLegend(
                      'Leave',
                      const Color(0xFF9A6700),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  'Tap a date to mark attendance. Future dates are disabled.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: muted,
                    fontSize: 10.sp,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _attendanceCount(
      String label,
      int count,
      Color foreground,
      Color background,
      ) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 9.h, horizontal: 5.w),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(11.r),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              color: foreground,
              fontSize: 16.sp,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 9.5.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _attendanceLegend(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7.w,
          height: 7.w,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 5.w),
        Text(
          label,
          style: TextStyle(
            color: muted,
            fontSize: 9.5.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Color _attendanceStatusColor(String? status) {
    switch (status) {
      case 'present':
        return const Color(0xFF267647);
      case 'absent':
        return const Color(0xFFB42318);
      case 'leave':
        return const Color(0xFF9A6700);
      default:
        return muted;
    }
  }

  void _showAttendanceOptions(DateTime date) {
    final currentStatus = attendanceController.statusFor(date);

    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 18.h + MediaQuery.of(sheetContext).viewPadding.bottom),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F5F0),
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(22.r),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: line,
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            ),
            SizedBox(height: 13.h),
            Text(
              'Attendance • ${_formatDate(date)}',
              style: TextStyle(
                color: ink,
                fontSize: 15.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 8.h),
            _attendanceOption(
              label: 'Present',
              subtitle: 'Student attended the class',
              icon: Icons.check_circle_rounded,
              color: const Color(0xFF267647),
              onTap: () {
                Navigator.pop(sheetContext);
                attendanceController.markAttendance(date, 'present');
              },
            ),
            _attendanceOption(
              label: 'Absent',
              subtitle: 'Student did not attend the class',
              icon: Icons.cancel_rounded,
              color: const Color(0xFFB42318),
              onTap: () {
                Navigator.pop(sheetContext);
                attendanceController.markAttendance(date, 'absent');
              },
            ),
            _attendanceOption(
              label: 'Leave',
              subtitle: 'Approved or recorded leave',
              icon: Icons.event_busy_rounded,
              color: const Color(0xFF9A6700),
              onTap: () {
                Navigator.pop(sheetContext);
                attendanceController.markAttendance(date, 'leave');
              },
            ),
            if (currentStatus != null)
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  attendanceController.clearAttendance(date);
                },
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Clear attendance for this date'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _attendanceOption({
    required String label,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
      leading: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          color: color.withValues(alpha: .10),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Icon(icon, color: color, size: 21.sp),
      ),
      title: Text(
        label,
        style: TextStyle(
          color: ink,
          fontSize: 13.sp,
          fontWeight: FontWeight.w800,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: muted,
          fontSize: 10.sp,
        ),
      ),
      onTap: onTap,
    );
  }

  Widget _section(String title) => Padding(
    padding: EdgeInsets.only(bottom: 9.h),
    child: Text(
      title,
      style: TextStyle(
        color: ink,
        fontWeight: FontWeight.w800,
        fontSize: 15.sp,
      ),
    ),
  );

  Widget _infoCard(List<Widget> children) => Container(
    padding: EdgeInsets.all(13.w),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16.r),
      border: Border.all(color: line),
    ),
    child: Column(children: children),
  );

  Widget _info(String label, String value, IconData icon) => Padding(
    padding: EdgeInsets.symmetric(vertical: 7.h),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17.sp, color: brown),
        SizedBox(width: 9.w),
        SizedBox(
          width: 105.w,
          child: Text(
            label,
            style: TextStyle(color: muted, fontSize: 10.5.sp),
          ),
        ),
        Expanded(
          child: Text(
            value.isEmpty ? '—' : value,
            style: TextStyle(
              color: ink,
              fontSize: 11.5.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _metric(String label, double value, {Color color = ink}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(color: muted, fontSize: 9.5.sp),
      ),
      SizedBox(height: 5.h),
      Text(
        '₹${value.toStringAsFixed(0)}',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: 13.sp,
        ),
      ),
    ],
  );

  Widget _periodCard(Map<String, dynamic> p) {
    final due = _number(p['amountDue']);
    final paid = _number(p['amountPaid']);
    final balance = (due - paid).clamp(0, double.infinity).toDouble();
    final end = _date(p['endDate']);
    final status = _periodStatus(p);
    final payments = (p['payments'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    final color = status == 'Paid'
        ? const Color(0xFF267647)
        : status == 'Overdue'
        ? const Color(0xFFB42318)
        : status == 'Partial'
        ? const Color(0xFF9A6700)
        : muted;
    return Container(
      margin: EdgeInsets.only(bottom: 9.h),
      padding: EdgeInsets.all(13.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15.r),
        border: Border.all(color: line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${_formatDate(_date(p['startDate']))} – ${_formatDate(end)}',
                  style: TextStyle(
                    color: ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.sp,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: 10.sp,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(child: _metric('Fee due', due)),
              Expanded(
                child: _metric('Paid', paid, color: const Color(0xFF267647)),
              ),
              Expanded(
                child: _metric(
                  'Remaining',
                  balance,
                  color: balance > 0
                      ? const Color(0xFFB54708)
                      : const Color(0xFF267647),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          if (payments.isNotEmpty) ...[
            SizedBox(height: 9.h),
            Text(
              'Payments applied to this period',
              style: TextStyle(
                color: muted,
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 5.h),
            ...payments.map(
                  (pay) => Padding(
                padding: EdgeInsets.symmetric(vertical: 3.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${_formatDate(_date(pay['date']))} • ${(pay['method'] ?? 'Payment').toString()}',
                        style: TextStyle(color: muted, fontSize: 10.5.sp),
                      ),
                    ),
                    Text(
                      '₹${_number(pay['appliedAmount'] ?? pay['amount']).toStringAsFixed(0)}',
                      style: TextStyle(
                        color: ink,
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _paymentCard(Map<String, dynamic> p) => Container(
    margin: EdgeInsets.only(bottom: 8.h),
    padding: EdgeInsets.all(12.w),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14.r),
      border: Border.all(color: line),
    ),
    child: Row(
      children: [
        Container(
          width: 38.w,
          height: 38.w,
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5E9),
            borderRadius: BorderRadius.circular(11.r),
          ),
          child: Icon(
            Icons.check_rounded,
            color: const Color(0xFF267647),
            size: 20.sp,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                (p['method'] ?? 'Payment').toString(),
                style: TextStyle(
                  color: ink,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                '${_formatDate(_date(p['date']))}${(p['note'] ?? '').toString().trim().isEmpty ? '' : ' • ${p['note']}'}',
                style: TextStyle(color: muted, fontSize: 10.5.sp),
              ),
            ],
          ),
        ),
        Text(
          '₹${_number(p['amount']).toStringAsFixed(0)}',
          style: TextStyle(
            color: ink,
            fontSize: 13.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );

  InputDecoration _decoration(String label) => InputDecoration(
    labelText: label,
    labelStyle: TextStyle(color: muted, fontSize: 12.sp),
    filled: true,
    fillColor: const Color(0xFFFCFAF7),
    contentPadding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 13.h),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(13.r),
      borderSide: const BorderSide(color: line),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(13.r),
      borderSide: const BorderSide(color: line),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(13.r),
      borderSide: const BorderSide(color: brown, width: 1.4),
    ),
  );

  List<Map<String, dynamic>> _periods(Map<String, dynamic> d, double monthly) {
    final raw = d['feePeriods'];
    if (raw is List)
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    final enrollment = _date(d['enrollmentDate']);
    if (enrollment == null) return [];
    return [
      {
        'startDate': Timestamp.fromDate(enrollment),
        'endDate': Timestamp.fromDate(_addMonths(enrollment, 1)),
        'amountDue': monthly,
        'amountPaid': _number(d['initialPaymentAmount']),
        'payments': <Map<String, dynamic>>[],
      },
    ];
  }

  List<Map<String, dynamic>> _payments(Map<String, dynamic> d) =>
      (d['paymentHistory'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList()
          .reversed
          .toList();

  String _periodStatus(Map<String, dynamic> p) {
    final due = _number(p['amountDue']);
    final paid = _number(p['amountPaid']);
    final end = _date(p['endDate']);
    if (paid >= due) return 'Paid';
    if (end != null && DateTime.now().isAfter(end)) return 'Overdue';
    return paid > 0 ? 'Partial' : 'Unpaid';
  }

  String _stringList(dynamic v) =>
      v is List ? v.map((e) => e.toString()).join(', ') : (v ?? '—').toString();

  double _number(dynamic v) =>
      v is num ? v.toDouble() : double.tryParse('$v') ?? 0;

  DateTime? _date(dynamic v) {
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    if (v is String) return DateTime.tryParse(v);
    return null;
  }

  String _formatDate(DateTime? d) {
    if (d == null) return '—';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  DateTime _addMonths(DateTime date, int months) {
    final index = date.month - 1 + months;
    final year = date.year + index ~/ 12;
    final month = index % 12 + 1;
    final last = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, date.day > last ? last : date.day);
  }
}

class _EditStudentInformationSheet extends StatefulWidget {
  const _EditStudentInformationSheet({
    required this.studentDocId,
    required this.initialData,
  });

  final String studentDocId;
  final Map<String, dynamic> initialData;

  @override
  State<_EditStudentInformationSheet> createState() =>
      _EditStudentInformationSheetState();
}

class _EditStudentInformationSheetState
    extends State<_EditStudentInformationSheet> {
  static const _ink = Color(0xFF30251E);
  static const _brown = Color(0xFF704321);
  static const _muted = Color(0xFF87796D);
  static const _line = Color(0xFFE8DDD1);
  static const _bg = Color(0xFFF8F5F0);
  static const _currentCentreValue = '__current_centre__';

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _studentPhoneController;
  late final TextEditingController _parentPhoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _centreAreaController;
  late final TextEditingController _classController;
  late final TextEditingController _streamController;
  late final TextEditingController _subjectsController;
  late final TextEditingController _batchController;
  late final TextEditingController _facultyController;

  String? _selectedCentreId;
  String _centreName = '';
  DateTime? _enrollmentDate;
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _latestCentres = [];
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _centresStream;
  bool _isSaving = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _centresStream =
        FirebaseFirestore.instance.collection('offline_centres').snapshots();
    final data = widget.initialData;
    _nameController = TextEditingController(
      text: (data['fullName'] ?? data['studentName'] ?? '').toString(),
    );
    _studentPhoneController = TextEditingController(
      text: (data['studentPhone'] ?? data['phone'] ?? '').toString(),
    );
    _parentPhoneController = TextEditingController(
      text: (data['parentPhone'] ?? '').toString(),
    );
    _addressController = TextEditingController(
      text: (data['address'] ?? '').toString(),
    );
    _selectedCentreId = (data['centreId'] ?? '').toString().trim().isEmpty
        ? null
        : data['centreId'].toString();
    _centreName = (data['centreName'] ?? '').toString();
    _centreAreaController = TextEditingController(
      text: (data['centreArea'] ?? '').toString(),
    );
    _classController = TextEditingController(
      text: (data['className'] ?? '').toString(),
    );
    _streamController = TextEditingController(
      text: (data['stream'] ?? '').toString(),
    );
    _subjectsController = TextEditingController(
      text: _subjectText(data['subjects']),
    );
    _batchController = TextEditingController(
      text: (data['batchName'] ?? data['batch'] ?? '').toString(),
    );
    final facultyValue = data['faculty'];
    _facultyController = TextEditingController(
      text: (data['facultyName'] ??
          (facultyValue is Map ? facultyValue['name'] : facultyValue) ??
          '')
          .toString(),
    );
    _enrollmentDate = _readDate(data['enrollmentDate']);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _studentPhoneController.dispose();
    _parentPhoneController.dispose();
    _addressController.dispose();
    _centreAreaController.dispose();
    _classController.dispose();
    _streamController.dispose();
    _subjectsController.dispose();
    _batchController.dispose();
    _facultyController.dispose();
    super.dispose();
  }

  static String _subjectText(dynamic value) {
    if (value is List) return value.map((e) => e.toString()).join(', ');
    return (value ?? '').toString();
  }

  static DateTime? _readDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Select enrolment date';
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Future<void> _pickEnrollmentDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _enrollmentDate ?? now,
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year, now.month, now.day),
      helpText: 'Select enrolment date',
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: _brown,
            surface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        _enrollmentDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  List<String> _parseSubjects(String value) {
    final seen = <String>{};
    final result = <String>[];
    for (final raw in value.split(RegExp(r'[,;\n]'))) {
      final subject = raw.trim();
      if (subject.isNotEmpty && seen.add(subject.toLowerCase())) {
        result.add(subject);
      }
    }
    return result;
  }

  String? _dropdownCentreValue(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
      ) {
    if (_selectedCentreId != null && docs.any((doc) => doc.id == _selectedCentreId)) {
      return _selectedCentreId;
    }
    if (_centreName.trim().isNotEmpty) {
      for (final doc in docs) {
        if ((doc.data()['name'] ?? '').toString().trim().toLowerCase() ==
            _centreName.trim().toLowerCase()) {
          return doc.id;
        }
      }
      return _currentCentreValue;
    }
    return null;
  }

  Widget _centreField() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _centresStream,
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ??
            <QueryDocumentSnapshot<Map<String, dynamic>>>[];
        _latestCentres = docs;
        final selectedValue = _dropdownCentreValue(docs);
        final hasCurrentCentre = selectedValue == _currentCentreValue;
        final items = <DropdownMenuItem<String>>[
          if (hasCurrentCentre)
            DropdownMenuItem<String>(
              value: _currentCentreValue,
              child: Text(
                'Current: $_centreName',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ...docs.map((doc) {
            final data = doc.data();
            final name = (data['name'] ?? 'Unnamed centre').toString();
            final area = (data['area'] ?? '').toString();
            return DropdownMenuItem<String>(
              value: doc.id,
              child: Text(
                area.isEmpty ? name : '$name • $area',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<String>(
              value: selectedValue,
              isExpanded: true,
              decoration: _inputDecoration('Centre', Icons.apartment_rounded),
              hint: const Text('Select centre'),
              items: items,
              onChanged: _isSaving
                  ? null
                  : (value) {
                if (value == null || value == _currentCentreValue) return;
                QueryDocumentSnapshot<Map<String, dynamic>>? selected;
                for (final doc in docs) {
                  if (doc.id == value) {
                    selected = doc;
                    break;
                  }
                }
                if (selected == null) return;
                final centre = selected.data();
                setState(() {
                  _selectedCentreId = selected!.id;
                  _centreName = (centre['name'] ?? '').toString();
                  _centreAreaController.text =
                      (centre['area'] ?? '').toString();
                });
              },
            ),
            if (snapshot.hasError)
              Padding(
                padding: EdgeInsets.only(top: 5.h, left: 3.w),
                child: Text(
                  'Could not load centres. Existing centre details are kept.',
                  style: TextStyle(color: Colors.red.shade700, fontSize: 10.sp),
                ),
              )
            else if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData)
              Padding(
                padding: EdgeInsets.only(top: 5.h, left: 3.w),
                child: Text(
                  'Loading available centres…',
                  style: TextStyle(color: _muted, fontSize: 10.sp),
                ),
              ),
          ],
        );
      },
    );
  }

  Future<void> _save() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;
    if (_enrollmentDate == null) {
      setState(() => _errorMessage = 'Please select the enrolment date.');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = '';
    });

    final name = _nameController.text.trim();
    final studentPhone = _studentPhoneController.text.trim();
    final batchName = _batchController.text.trim();
    final facultyName = _facultyController.text.trim();
    final updates = <String, dynamic>{
      'fullName': name,
      'studentName': name,
      'studentPhone': studentPhone,
      'parentPhone': _parentPhoneController.text.trim(),
      'address': _addressController.text.trim(),
      'centreName': _centreName.trim(),
      'centreArea': _centreAreaController.text.trim(),
      'className': _classController.text.trim(),
      'stream': _streamController.text.trim(),
      'subjects': _parseSubjects(_subjectsController.text),
      'batchName': batchName,
      'facultyName': facultyName,
      'enrollmentDate': Timestamp.fromDate(DateTime(
        _enrollmentDate!.year,
        _enrollmentDate!.month,
        _enrollmentDate!.day,
      )),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    // Keep the legacy fields used by older student records in sync.
    if (widget.initialData.containsKey('phone')) {
      updates['phone'] = studentPhone;
    }
    if (widget.initialData.containsKey('batch')) {
      updates['batch'] = batchName;
    }

    // Preserve the existing faculty object and update its visible name when
    // that legacy structure is used by this student's record.
    final existingFaculty = widget.initialData['faculty'];
    if (existingFaculty is Map) {
      updates['faculty'] = <String, dynamic>{
        ...Map<String, dynamic>.from(existingFaculty),
        'name': facultyName,
      };
    } else if (existingFaculty is String) {
      updates['faculty'] = facultyName;
    }

    // Resolve the selected centre from the current centre records. If the old
    // centre is no longer present, leave its existing ID untouched.
    String? centreId = _selectedCentreId;
    Map<String, dynamic>? selectedCentreData;
    for (final doc in _latestCentres) {
      if (centreId != null && doc.id == centreId) {
        selectedCentreData = doc.data();
        break;
      }
      if (centreId == null &&
          (doc.data()['name'] ?? '').toString().trim().toLowerCase() ==
              _centreName.trim().toLowerCase()) {
        centreId = doc.id;
        selectedCentreData = doc.data();
        break;
      }
    }
    if (centreId != null && centreId.isNotEmpty) {
      updates['centreId'] = centreId;
    }
    if (selectedCentreData != null) {
      updates['centreName'] =
          (selectedCentreData['name'] ?? _centreName).toString();
      // Preserve the editable area text unless the selected centre changed.
      updates['centreArea'] = _centreAreaController.text.trim();
    }

    try {
      await FirebaseFirestore.instance
          .collection('students')
          .doc(widget.studentDocId)
          .update(updates);

      if (!mounted) return;
      Navigator.of(context).pop();
      Get.snackbar(
        'Student information updated',
        'All student information changes have been saved successfully.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.white,
        colorText: _ink,
        margin: const EdgeInsets.all(12),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = 'Could not save the changes. Please try again.';
      });
    }
  }

  InputDecoration _inputDecoration(String label, IconData icon) =>
      InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: _muted, fontSize: 12.sp),
        prefixIcon: Icon(icon, color: _brown, size: 18.sp),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 13.w,
          vertical: 13.h,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13.r),
          borderSide: const BorderSide(color: _line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13.r),
          borderSide: const BorderSide(color: _line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13.r),
          borderSide: const BorderSide(color: _brown, width: 1.4),
        ),
      );

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    int minLines = 1,
    int maxLines = 1,
    String? helperText,
  }) {
    return TextFormField(
      controller: controller,
      enabled: !_isSaving,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      minLines: minLines,
      maxLines: maxLines,
      decoration: _inputDecoration(label, icon).copyWith(
        helperText: helperText,
        helperStyle: TextStyle(color: _muted, fontSize: 9.5.sp),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: _bg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 18.h),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: _line,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 15.h),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Edit student information',
                          style: TextStyle(
                            color: _ink,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _isSaving
                            ? null
                            : () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded, color: _muted),
                      ),
                    ],
                  ),
                  Text(
                    'Personal and enrolment details',
                    style: TextStyle(color: _muted, fontSize: 11.sp),
                  ),
                  SizedBox(height: 14.h),
                  _textField(
                    controller: _nameController,
                    label: 'Student name',
                    icon: Icons.person_rounded,
                    textCapitalization: TextCapitalization.words,
                  ),
                  SizedBox(height: 11.h),
                  _textField(
                    controller: _studentPhoneController,
                    label: 'Student phone',
                    icon: Icons.phone_rounded,
                    keyboardType: TextInputType.phone,
                  ),
                  SizedBox(height: 11.h),
                  _textField(
                    controller: _parentPhoneController,
                    label: 'Parent / guardian phone',
                    icon: Icons.contact_phone_rounded,
                    keyboardType: TextInputType.phone,
                  ),
                  SizedBox(height: 11.h),
                  _textField(
                    controller: _addressController,
                    label: 'Address',
                    icon: Icons.location_on_outlined,
                    textCapitalization: TextCapitalization.sentences,
                    minLines: 2,
                    maxLines: 3,
                  ),
                  SizedBox(height: 18.h),
                  Text(
                    'Enrolment details',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  _centreField(),
                  SizedBox(height: 11.h),
                  _textField(
                    controller: _centreAreaController,
                    label: 'Centre area',
                    icon: Icons.place_outlined,
                    textCapitalization: TextCapitalization.words,
                  ),
                  SizedBox(height: 11.h),
                  _textField(
                    controller: _classController,
                    label: 'Class',
                    icon: Icons.school_rounded,
                    textCapitalization: TextCapitalization.words,
                  ),
                  SizedBox(height: 11.h),
                  _textField(
                    controller: _streamController,
                    label: 'Stream (Science / Commerce, etc.)',
                    icon: Icons.category_rounded,
                    textCapitalization: TextCapitalization.words,
                  ),
                  SizedBox(height: 11.h),
                  _textField(
                    controller: _subjectsController,
                    label: 'Subjects',
                    icon: Icons.menu_book_rounded,
                    textCapitalization: TextCapitalization.words,
                    minLines: 2,
                    maxLines: 3,
                    helperText: 'Enter multiple subjects separated by commas.',
                  ),
                  SizedBox(height: 11.h),
                  _textField(
                    controller: _batchController,
                    label: 'Batch',
                    icon: Icons.schedule_rounded,
                    textCapitalization: TextCapitalization.words,
                  ),
                  SizedBox(height: 11.h),
                  _textField(
                    controller: _facultyController,
                    label: 'Faculty',
                    icon: Icons.person_outline_rounded,
                    textCapitalization: TextCapitalization.words,
                  ),
                  SizedBox(height: 11.h),
                  InkWell(
                    onTap: _isSaving ? null : _pickEnrollmentDate,
                    borderRadius: BorderRadius.circular(13.r),
                    child: InputDecorator(
                      decoration: _inputDecoration(
                        'Enrolled on',
                        Icons.event_available_rounded,
                      ).copyWith(
                        suffixIcon: const Icon(
                          Icons.calendar_month_rounded,
                          color: _brown,
                        ),
                      ),
                      child: Text(
                        _formatDate(_enrollmentDate),
                        style: TextStyle(
                          color: _enrollmentDate == null ? _muted : _ink,
                          fontSize: 13.sp,
                        ),
                      ),
                    ),
                  ),
                  if (_errorMessage.isNotEmpty) ...[
                    SizedBox(height: 10.h),
                    Text(
                      _errorMessage,
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                  SizedBox(height: 16.h),
                  SizedBox(
                    width: double.infinity,
                    height: 48.h,
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : _save,
                      icon: _isSaving
                          ? SizedBox(
                        width: 17.w,
                        height: 17.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Icon(Icons.save_rounded),
                      label: Text(_isSaving ? 'Saving…' : 'Save changes'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _brown,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13.r),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
