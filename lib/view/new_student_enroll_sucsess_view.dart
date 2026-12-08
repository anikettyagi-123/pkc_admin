import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/new_student_enrollemnt_controller.dart';
import 'new_student_enrollment_view.dart';

class StudentEnrollmentSuccessScreen extends StatelessWidget {
  const StudentEnrollmentSuccessScreen({
    super.key,
    required this.studentId,
    required this.studentName,
    required this.studentPhone,
    required this.parentPhone,
    required this.centreName,
    required this.className,
    required this.monthlyFee,
    required this.feeStatus,
  });

  final String studentId;
  final String studentName;
  final String studentPhone;
  final String parentPhone;
  final String centreName;
  final String className;
  final String monthlyFee;
  final String feeStatus;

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
      automaticallyImplyLeading: false,
      title: Text(
        'Enrollment Complete',
        style: TextStyle(
          fontSize: 19.sp,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
      ),
    ),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          children: [
            SizedBox(height: 12.h),
            Container(
              height: 82.w,
              width: 82.w,
              decoration: const BoxDecoration(
                color: Color(0xFFE6F3E8),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_rounded,
                size: 48.sp,
                color: const Color(0xFF2E7D32),
              ),
            ),
            SizedBox(height: 18.h),
            Text(
              'Student Enrolled Successfully',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.w900,
                color: ink,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'The student record has been saved to Firebase.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.sp, color: muted),
            ),
            SizedBox(height: 22.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(18.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'STUDENT ID',
                    style: TextStyle(
                      fontSize: 10.sp,
                      letterSpacing: 1.3,
                      fontWeight: FontWeight.w800,
                      color: muted,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Expanded(
                        child: SelectableText(
                          studentId,
                          style: TextStyle(
                            fontSize: 26.sp,
                            fontWeight: FontWeight.w900,
                            color: brown,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Copy student ID',
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: studentId),
                          );
                          Get.snackbar(
                            'Copied',
                            'Student ID copied',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: brown,
                            colorText: Colors.white,
                          );
                        },
                        icon: const Icon(Icons.copy_rounded, color: brown),
                      ),
                    ],
                  ),
                  const Divider(color: border, height: 24),
                  _detail(Icons.person_outline_rounded, 'Student name', studentName),
                  _detail(Icons.phone_outlined, 'Student mobile', studentPhone),
                  _detail(Icons.family_restroom_rounded, 'Parent mobile', parentPhone),
                  _detail(Icons.location_city_outlined, 'Centre', centreName),
                  _detail(Icons.school_outlined, 'Class', className),
                  _detail(Icons.currency_rupee_rounded, 'Monthly fee', _formatFee(monthlyFee)),
                  _detail(
                    feeStatus.toLowerCase() == 'paid'
                        ? Icons.check_circle_outline_rounded
                        : Icons.pending_outlined,
                    'Initial fee status',
                    feeStatus,
                    valueColor: feeStatus.toLowerCase() == 'paid'
                        ? const Color(0xFF2E7D32)
                        : const Color(0xFFB45309),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),
            SizedBox(
              width: double.infinity,
              height: 52.h,
              child: ElevatedButton(
                onPressed: () => Get.until((route) => route.isFirst),
                style: ElevatedButton.styleFrom(
                  backgroundColor: brown,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                ),
                child: Text(
                  'Back to Dashboard',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            SizedBox(height: 10.h),
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: OutlinedButton(
                onPressed: () {
                  // Delete the old GetX controller and open a fresh form.
                  // The old controller's values cannot leak into the next
                  // student's enrollment.
                  if (Get.isRegistered<StudentEnrollmentController>()) {
                    Get.delete<StudentEnrollmentController>(force: true);
                  }
                  Get.off(() => StudentEnrollmentFormScreen());
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: brown,
                  side: const BorderSide(color: border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                ),
                child: const Text('Enroll Another Student'),
              ),
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    ),
  );

  static String _formatFee(String value) {
    final amount = double.tryParse(value.trim());
    if (amount == null) return value.trim().isEmpty ? '—' : value;
    return '₹${amount == amount.roundToDouble() ? amount.toStringAsFixed(0) : amount.toStringAsFixed(2)} / month';
  }

  Widget _detail(
      IconData icon,
      String label,
      String value, {
        Color? valueColor,
      }) =>
      Padding(
        padding: EdgeInsets.only(top: 12.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18.sp, color: brown),
            SizedBox(width: 10.w),
            SizedBox(
              width: 105.w,
              child: Text(
                label,
                style: TextStyle(fontSize: 11.5.sp, color: muted),
              ),
            ),
            Expanded(
              child: Text(
                value.trim().isEmpty ? '—' : value,
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: valueColor ?? ink,
                ),
              ),
            ),
          ],
        ),
      );
}
