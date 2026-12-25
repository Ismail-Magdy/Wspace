import "package:flutter/material.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/widgets/custom_app_bar.dart";
import "package:wspace/core/widgets/empty_state_widget.dart";

/// Empty Until The Notifications Feature Reads Real Notifications.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: CustomAppBar(
        text: "الإشعارات",
        backgroundColor: AppColors.scaffoldBackground,
      ),
      body: Center(
        child: EmptyStateWidget(
          icon: Icons.notifications_none_rounded,
          message: "لا توجد إشعارات حالياً",
        ),
      ),
    );
  }
}
