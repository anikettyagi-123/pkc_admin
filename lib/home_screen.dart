import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pkc_admin/view/active_student_list.dart';
import 'package:pkc_admin/view/annoumeny_view.dart';
import 'package:pkc_admin/view/curusol_view.dart';
import 'package:pkc_admin/view/discount_view.dart';
import 'package:pkc_admin/view/doubts_view.dart';

import 'package:pkc_admin/view/new_student_enrollment_view.dart';
import 'package:pkc_admin/view/offline_centre_view.dart';
import 'package:pkc_admin/view/review_view.dart';
import 'package:pkc_admin/view/study_view.dart';
import 'package:pkc_admin/view/universal_notification_view.dart';



class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({
    super.key,
    this.onUploadOfflineCentre,
    this.onEnrollStudent,
    this.onViewEnrolledStudents,
  });

  final VoidCallback? onUploadOfflineCentre;
  final VoidCallback? onEnrollStudent;
  final VoidCallback? onViewEnrolledStudents;

  static const Color _bg = Color(0xFFF8F5F0);
  static const Color _ink = Color(0xFF30251E);
  static const Color _brown = Color(0xFF704321);
  static const Color _muted = Color(0xFF87796D);
  static const Color _border = Color(0xFFE9DED2);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 28.h),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Header with PKC logo
                  Row(
                    children: [
                      Container(
                        width: 54.w,
                        height: 54.w,
                        padding: EdgeInsets.all(5.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(color: _border),
                          boxShadow: [
                            BoxShadow(
                              color: _brown.withValues(alpha: 0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Image.asset(
                          'assets/logo.webp',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.school_rounded,
                              size: 27.sp,
                              color: _brown,
                            );
                          },
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PRAMOD KUMAR CLASSES',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.45,
                                color: _ink,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'ADMIN PANEL  •  Way to Success',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: _muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        width: 42.w,
                        height: 42.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(color: _border),
                        ),
                        child: Icon(
                          Icons.notifications_none_rounded,
                          size: 22.sp,
                          color: _ink,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 28.h),

                  Text(
                    'Good to see you,',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: _muted,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Let’s manage your\nclassroom.',
                    style: TextStyle(
                      fontSize: 30.sp,
                      height: 1.16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: _ink,
                    ),
                  ),

                  SizedBox(height: 18.h),

                  const _WelcomeCard(),

                  SizedBox(height: 27.h),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          'Quick actions',
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w800,
                            color: _ink,
                          ),
                        ),
                      ),
                      Text(
                        '4 modules',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: _muted,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 5.h),

                  Text(
                    'Choose what you want to manage today.',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: _muted,
                    ),
                  ),

                  SizedBox(height: 16.h),

                  _ActionCard(
                    icon: Icons.add_business_rounded,
                    title: 'Upload Offline Centre',
                    subtitle: 'Add centre details, facilities and batches',
                    accent: const Color(0xFF9A6133),
                    onTap: () {
                      if (onUploadOfflineCentre != null) {
                        onUploadOfflineCentre!();
                      } else {
                        Get.to(() => OfflineCentreFormScreen());
                      }
                    },
                  ),

                  SizedBox(height: 12.h),

                  _ActionCard(
                    icon: Icons.person_add_alt_1_rounded,
                    title: 'Enroll New Student',
                    subtitle: 'Create a student profile and Student ID',
                    accent: const Color(0xFF52765F),
                    onTap: () {
                      if (onEnrollStudent != null) {
                        onEnrollStudent!();
                      } else {
                        Get.to(() => StudentEnrollmentFormScreen());
                      }
                    },
                  ),

                  SizedBox(height: 12.h),

                  _ActionCard(
                    icon: Icons.groups_2_rounded,
                    title: 'View Enrolled Students',
                    subtitle: 'Browse student records and enrollment status',
                    accent: const Color(0xFF6874A1),
                    onTap: () {
                      if (onViewEnrolledStudents != null) {
                        onViewEnrolledStudents!();
                      } else {
                        Get.to(() => EnrolledStudentsListView());
                      }
                    },
                  ),

                  SizedBox(height: 12.h),

                  _ActionCard(
                    icon: Icons.confirmation_number_outlined,
                    title: 'Discount Vouchers',
                    subtitle: 'Create and manage fee discount coupons',
                    accent: const Color(0xFF9A6B36),
                    onTap: () {
                      Get.to(() => FeeDiscountVoucherView());
                    },
                  ),
                  SizedBox(height: 12.h),
                  _ActionCard(
                    icon: Icons.confirmation_number_outlined,
                    title: 'uploads study material ',
                    subtitle: 'Create and manage study material',
                    accent: const Color(0xFF9A6B36),
                    onTap: () {
                      Get.to(() => StudyMaterialView());
                    },
                  ),
                  SizedBox(height: 12.h),
                  _ActionCard(
                    icon: Icons.confirmation_number_outlined,
                    title: 'uploads top header  ',
                    subtitle: 'Create and manage top header ',
                    accent: const Color(0xFF9A6B36),
                    onTap: () {
                      Get.to(() => CarouselManagerView());
                    },
                  ),
                  SizedBox(height: 12.h),
                  _ActionCard(
                    icon: Icons.confirmation_number_outlined,
                    title: 'uploads annoucement ',
                    subtitle: 'Create and manage new announcement ',
                    accent: const Color(0xFF9A6B36),
                    onTap: () {
                      Get.to(() => AnnouncementView());
                    },
                  ),
                  SizedBox(height: 12.h),
                  _ActionCard(
                    icon: Icons.confirmation_number_outlined,
                    title: 'uploads student review  ',
                    subtitle: 'Create and manange student review  ',
                    accent: const Color(0xFF9A6B36),
                    onTap: () {
                      Get.to(() => StudentReviewView());
                    },
                  ),
                  SizedBox(height: 12.h),
                  _ActionCard(
                    icon: Icons.confirmation_number_outlined,
                    title: 'uploads notification   ',
                    subtitle: 'Create and manange notification   ',
                    accent: const Color(0xFF9A6B36),
                    onTap: () {
                      Get.to(() => UniversalNotificationView());
                    },
                  ),
                  SizedBox(height: 12.h),
                  _ActionCard(
                    icon: Icons.confirmation_number_outlined,
                    title: 'solve student doubts    ',
                    subtitle: 'check student doubts    ',
                    accent: const Color(0xFF9A6B36),
                    onTap: () {
                      Get.to(() => DoubtsView());
                    },
                  ),

                  SizedBox(height: 24.h),

                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0E7DC),
                      borderRadius: BorderRadius.circular(18.r),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.tips_and_updates_outlined,
                          color: _brown,
                          size: 22.sp,
                        ),
                        SizedBox(width: 11.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'A simpler way to manage PKC',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w700,
                                  color: _ink,
                                ),
                              ),
                              SizedBox(height: 5.h),
                              Text(
                                'Centres and student records will be connected '
                                    'to your shared Firebase database.',
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  height: 1.45,
                                  color: _muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 18.h),

                  Center(
                    child: Text(
                      'PRAMOD KUMAR CLASSES  •  ADMIN',
                      style: TextStyle(
                        fontSize: 9.sp,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFB0A397),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF79502F),
            Color(0xFF4D3020),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF704321).withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    'YOUR ADMIN WORKSPACE',
                    style: TextStyle(
                      color: const Color(0xFFF3D9B9),
                      fontSize: 9.sp,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  'Build better\nlearning, every day.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20.sp,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Manage centres and students in one place.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.76),
                    fontSize: 11.sp,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 12.w),

          // PKC logo in the welcome card
          Container(
            width: 76.w,
            height: 76.w,
            padding: EdgeInsets.all(9.w),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFF1D3AE),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/logo.webp',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.auto_stories_rounded,
                    size: 38.sp,
                    color: const Color(0xFF79502F),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFFFDFC),
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          padding: EdgeInsets.all(15.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: const Color(0xFFECE3D9),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 52.w,
                height: 52.w,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Icon(
                  icon,
                  color: accent,
                  size: 25.sp,
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: const Color(0xFF30251E),
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: const Color(0xFF87796D),
                        fontSize: 11.sp,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: accent,
                size: 16.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
