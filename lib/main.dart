
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:pkc_admin/view/admin_auth_gate.dart';

import 'firebase_options.dart';
import 'home_screen.dart';
import 'controllers/admin_auth_controller.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ============================================================
  // FIREBASE
  // ============================================================

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ============================================================
  // ADMIN AUTH CONTROLLER
  // ============================================================

  Get.put(AdminAuthController(), permanent: true);

  runApp(const MyApp());
}

// ================================================================
// IN-APP UPDATE
// ================================================================

Future<void> _checkForInAppUpdate() async {
  try {
    final AppUpdateInfo info =
    await InAppUpdate.checkForUpdate();

    debugPrint(
      '========== MVN ADMIN IN-APP UPDATE ==========',
    );

    debugPrint(
      'updateAvailability → '
          '${info.updateAvailability}',
    );

    debugPrint(
      'immediateUpdateAllowed → '
          '${info.immediateUpdateAllowed}',
    );

    debugPrint(
      'flexibleUpdateAllowed → '
          '${info.flexibleUpdateAllowed}',
    );

    debugPrint(
      'availableVersionCode → '
          '${info.availableVersionCode}',
    );

    debugPrint(
      '=============================================',
    );

    if (info.updateAvailability ==
        UpdateAvailability.updateAvailable) {

      // ----------------------------------------------------------
      // IMMEDIATE UPDATE
      // ----------------------------------------------------------

      if (info.immediateUpdateAllowed) {
        debugPrint(
          '→ Starting IMMEDIATE update',
        );

        await InAppUpdate.performImmediateUpdate();

        // ----------------------------------------------------------
        // FLEXIBLE UPDATE
        // ----------------------------------------------------------

      } else if (info.flexibleUpdateAllowed) {
        debugPrint(
          '→ Starting FLEXIBLE update',
        );

        final AppUpdateResult result =
        await InAppUpdate.startFlexibleUpdate();

        if (result == AppUpdateResult.success) {
          await InAppUpdate.completeFlexibleUpdate();
        }

      } else {
        debugPrint(
          '→ Update available but neither '
              'Immediate nor Flexible update is allowed',
        );
      }
    } else {
      debugPrint(
        '→ No update available',
      );
    }
  } catch (e) {
    // Update failure should never break the admin app.
    debugPrint(
      'In-app update error: $e',
    );
  }
}

// ================================================================
// MVN ADMIN APP
// ================================================================

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    // ============================================================
    // IN-APP UPDATE
    // ============================================================

    WidgetsBinding.instance.addPostFrameCallback(
          (_) {
        _checkForInAppUpdate();
      },
    );

    return ScreenUtilInit(
      designSize: const Size(
        390,
        844,
      ),

      minTextAdapt: true,

      splitScreenMode: true,

      builder: (
          context,
          child,
          ) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,

          title: 'MVN Admin',

          theme: ThemeData(
            useMaterial3: true,

            scaffoldBackgroundColor:
            Colors.white,

            colorScheme:
            ColorScheme.fromSeed(
              seedColor:
              const Color(0xFFE60000),
            ),
          ),

          home: const AdminAuthGate(),
        );
      },
    );
  }
}
