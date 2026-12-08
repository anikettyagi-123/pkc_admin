
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/admin_auth_controller.dart';

class AdminLoginView extends GetView<AdminAuthController> {
  const AdminLoginView({super.key});

  static const Color navy = Color(0xFF17233F);
  static const Color gold = Color(0xFFC49A45);
  static const Color ivory = Color(0xFFFFF9F2);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 28.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 108.w,
                  height: 108.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24.r),
                    border: Border.all(
                      color: gold.withOpacity(0.45),
                    ),
                  ),
                  padding: EdgeInsets.all(14.w),
                  child: Image.asset(
                    'assets/logo.png',
                    fit: BoxFit.contain,
                  ),
                ),

                SizedBox(height: 30.h),

                Text(
                  'PKC ADMIN',
                  style: TextStyle(
                    fontSize: 27.sp,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    color: navy,
                  ),
                ),

                SizedBox(height: 8.h),

                Text(
                  'Pramod Kumar Classes',
                  style: TextStyle(
                    fontSize: 15.sp,
                    color: Colors.black54,
                  ),
                ),

                SizedBox(height: 12.h),

                Container(
                  width: 55.w,
                  height: 2.h,
                  color: gold,
                ),

                SizedBox(height: 42.h),

                Text(
                  'Administrator Login',
                  style: TextStyle(
                    fontSize: 21.sp,
                    fontWeight: FontWeight.w600,
                    color: navy,
                  ),
                ),

                SizedBox(height: 10.h),

                Text(
                  'Sign in with your authorized Google account '
                      'to access the administration panel.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.sp,
                    height: 1.6,
                    color: Colors.black54,
                  ),
                ),

                SizedBox(height: 30.h),

                Obx(() {
                  return SizedBox(
                    width: double.infinity,
                    height: 54.h,
                    child: ElevatedButton(
                      onPressed: controller.isLoading.value
                          ? null
                          : controller.signInWithGoogle,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: navy,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: controller.isLoading.value
                          ? SizedBox(
                        height: 22.h,
                        width: 22.w,
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.g_mobiledata,
                            size: 30,
                            color: Colors.white,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            'Continue with Google',
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),

                Obx(() {
                  if (controller.errorMessage.value.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  return Padding(
                    padding: EdgeInsets.only(top: 20.h),
                    child: Text(
                      controller.errorMessage.value,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 13.sp,
                      ),
                    ),
                  );
                }),

                SizedBox(height: 45.h),

                Text(
                  'Way to Success',
                  style: TextStyle(
                    color: gold,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
