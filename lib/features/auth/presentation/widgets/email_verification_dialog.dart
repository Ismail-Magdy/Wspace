import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/di/dependency_injection.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/custom_button.dart";
import "package:wspace/features/auth/presentation/cubit/email_verification_cubit.dart";
import "package:wspace/features/auth/presentation/cubit/email_verification_state.dart";
import "package:wspace/features/auth/presentation/widgets/auth_result_dialog.dart";

/// Shows The Verification Notice. The User Is Signed Out When It Closes,
/// Then [onSignedOut] Runs.
Future<void> showEmailVerificationDialog(
  BuildContext context, {
  required String title,
  required String message,
  required VoidCallback onSignedOut,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => BlocProvider<EmailVerificationCubit>(
      create: (_) => getIt<EmailVerificationCubit>(),
      child: EmailVerificationDialog(
        title: title,
        message: message,
        onSignedOut: onSignedOut,
      ),
    ),
  );
}

class EmailVerificationDialog extends StatelessWidget {
  const EmailVerificationDialog({
    super.key,
    required this.title,
    required this.message,
    required this.onSignedOut,
  });

  final String title;
  final String message;
  final VoidCallback onSignedOut;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<EmailVerificationCubit>();

    return PopScope(
      canPop: false,
      // The System Back Button Closes The Notice The Same Way As The Button
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          cubit.signOut();
        }
      },
      child: BlocConsumer<EmailVerificationCubit, EmailVerificationState>(
        listenWhen: (_, state) => state is EmailVerificationSignedOut,
        listener: (context, _) {
          Navigator.of(context).pop();
          onSignedOut();
        },
        builder: (context, state) => AuthResultDialog(
          title: title,
          message: message,
          isConfirmLoading: state is EmailVerificationSigningOut,
          onConfirm: cubit.signOut,
          footer: Column(
            children: [
              CustomButton(
                text: state is EmailVerificationResent
                    ? "تم إرسال الرابط مرة أخرى"
                    : "إعادة إرسال الرابط",
                color: AppColors.white,
                textColor: AppColors.primaryColor,
                height: 40.h,
                isLoading: state is EmailVerificationResending,
                onPressed: cubit.canResend ? cubit.resend : null,
              ),
              if (state is EmailVerificationResendFailure)
                Text(
                  state.message,
                  textAlign: .center,
                  style: AppFonts.bodySmall.copyWith(color: AppColors.errorRed),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
