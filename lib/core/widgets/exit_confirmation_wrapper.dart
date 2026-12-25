import "dart:io";

import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/theming/app_colors.dart";

/// Wraps the Home screen so the back button asks before exiting the app.
/// Texts depend on the app language, customize them per project.
class ExitConfirmationWrapper extends StatelessWidget {
  final Widget child;

  /// Runs First On Every Back Press. Returning True Means The Press Was
  /// Handled (For Example By Switching Tabs) And The Exit Dialog Is Skipped.
  final bool Function()? onBackPressed;

  const ExitConfirmationWrapper({
    super.key,
    required this.child,
    this.onBackPressed,
  });

  Future<bool> _onWillPop(BuildContext context) async {
    final shouldExit = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: .circular(16.r)),
        //
        title: Text(
          "الخروج من التطبيق",
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: .bold,
            color: Colors.black87,
          ),
        ),
        //
        content: Text(
          "هل أنت متأكد أنك تريد الخروج من التطبيق؟",
          style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade700),
        ),
        //
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              "إلغاء",
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.grey.shade600,
                fontWeight: .w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              "خروج",
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.primaryColor,
                fontWeight: .bold,
              ),
            ),
          ),
        ],
        //
      ),
    );

    if (shouldExit == true) {
      if (Platform.isAndroid) {
        SystemNavigator.pop();
      } else if (Platform.isIOS) {
        exit(0);
      }
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop || (onBackPressed?.call() ?? false)) {
          return;
        }
        _onWillPop(context);
      },
      child: child,
    );
  }
}
