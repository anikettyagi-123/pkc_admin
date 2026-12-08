
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/admin_auth_controller.dart';
import '../home_screen.dart';
import 'admin_login_view.dart';

class AdminAuthGate extends GetView<AdminAuthController> {
  const AdminAuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isChecking.value) {
        return const Scaffold(
          backgroundColor: Color(0xFFFFF9F2),
          body: Center(
            child: CircularProgressIndicator(
              color: Color(0xFF17233F),
            ),
          ),
        );
      }

      if (controller.isAuthorized.value) {
        return const AdminHomeScreen();
      }

      return const AdminLoginView();
    });
  }
}
