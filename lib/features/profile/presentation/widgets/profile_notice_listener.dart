import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/widgets/custom_feedback_dialog.dart";
import "package:wspace/features/profile/presentation/cubit/profile_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/profile_state.dart";

/// Shows The [ProfileCubit]'s One-Time Messages: A Snack Bar For Notices,
/// And A Dialog Once A Password Reset Link Is Sent.
class ProfileNoticeListener extends StatelessWidget {
  const ProfileNoticeListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ProfileCubit, ProfileState>(
          listenWhen: (previous, current) =>
              current is ProfileLoaded &&
              current.notice != null &&
              (previous is! ProfileLoaded || previous.notice != current.notice),
          listener: (context, state) {
            final notice = (state as ProfileLoaded).notice!;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(notice.message),
                  backgroundColor: notice.isError ? AppColors.errorRed : null,
                ),
              );
          },
        ),
        BlocListener<ProfileCubit, ProfileState>(
          listenWhen: (previous, current) =>
              current is ProfileLoaded &&
              current.resetSentTo != null &&
              (previous is! ProfileLoaded || previous.resetSentTo == null),
          listener: (context, state) => showFeedbackDialog(
            context,
            icon: Icons.mark_email_read_outlined,
            color: AppColors.successGreen,
            title: "اتبعتلك رسالة",
            message:
                "بعتنا لينك تغيير كلمة المرور على ${(state as ProfileLoaded).resetSentTo}",
          ),
        ),
      ],
      child: child,
    );
  }
}
