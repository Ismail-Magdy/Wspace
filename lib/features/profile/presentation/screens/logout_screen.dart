import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/constants/app_assets.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/custom_button.dart";
import "package:wspace/features/profile/presentation/cubit/logout_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/logout_state.dart";

/// هل تريد تسجيل الخروج؟ Confirming Signs Out And Returns To The Sign In
/// Entry, Clearing Every Screen Of The Session. Onboarding Is Not Shown
/// Again.
class LogoutScreen extends StatelessWidget {
  const LogoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LogoutCubit, LogoutState>(
      listener: (context, state) {
        switch (state) {
          case LogoutDone():
            context.pushNamedAndRemoveUntil(
              Routes.authEntryScreen,
              predicate: (_) => false,
            );
          case LogoutIdle(:final error?):
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(error),
                backgroundColor: AppColors.errorRed,
              ),
            );
          default:
            break;
        }
      },
      builder: (context, state) {
        final isBusy = state is LogoutInProgress || state is LogoutDone;
        return Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          body: SafeArea(
            child: Padding(
              padding: .fromLTRB(24.w, 24.h, 24.w, 16.h),
              child: Column(
                children: [
                  const Spacer(),
                  Text(
                    "هل تريد تسجيل الخروج؟",
                    textAlign: .center,
                    style: AppFonts.titleLarge,
                  ),
                  verticalSpace(8),
                  Text(
                    "هيتم تسجيل خروجك من حسابك، وتقدر تسجل دخولك تاني في أي وقت",
                    textAlign: .center,
                    style: AppFonts.bodySmall,
                  ),
                  verticalSpace(24),
                  Image.asset(AppAssets.logoutIllustration, height: 200.h),
                  const Spacer(flex: 2),
                  CustomButton(
                    text: "تأكيد تسجيل الخروج",
                    gradient: AppColors.primaryGradient,
                    height: 48.h,
                    borderRadius: 12.r,
                    isLoading: isBusy,
                    onPressed: isBusy
                        ? null
                        : context.read<LogoutCubit>().logOut,
                  ),
                  verticalSpace(10),
                  CustomButton(
                    text: "تراجع",
                    height: 48.h,
                    borderRadius: 12.r,
                    color: AppColors.white,
                    borderColor: AppColors.primaryColor,
                    textColor: AppColors.primaryColor,
                    onPressed: isBusy ? null : () => context.pop(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
