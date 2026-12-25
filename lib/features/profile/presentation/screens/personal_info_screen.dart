import "package:flutter/cupertino.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:skeletonizer/skeletonizer.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/widgets/error_screen.dart";
import "package:wspace/core/widgets/offline_mode_widget.dart";
import "package:wspace/features/profile/domain/entities/user_profile.dart";
import "package:wspace/features/profile/presentation/cubit/profile_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/profile_state.dart";
import "package:wspace/features/profile/presentation/widgets/edit_pen_button.dart";
import "package:wspace/features/profile/presentation/widgets/notifications_switch.dart";
import "package:wspace/features/profile/presentation/widgets/profile_labels.dart";
import "package:wspace/features/profile/presentation/widgets/profile_notice_listener.dart";
import "package:wspace/features/profile/presentation/widgets/profile_section_card.dart";
import "package:wspace/features/profile/presentation/widgets/profile_skeleton_data.dart";
import "package:wspace/features/profile/presentation/widgets/profile_top_bar.dart";

/// المعلومات الشخصية: Account Data, Preferences, And Logging Out.
class PersonalInfoScreen extends StatelessWidget {
  const PersonalInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileNoticeListener(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: Column(
          children: [
            const ProfileTopBar(title: "المعلومات الشخصية"),
            Expanded(
              child: BlocBuilder<ProfileCubit, ProfileState>(
                builder: (context, state) {
                  void retry() => context.read<ProfileCubit>().start();
                  return switch (state) {
                    ProfileLoading() => const Skeletonizer(
                      child: _InfoContent(
                        profile: ProfileSkeletonData.profile,
                        isSendingReset: false,
                      ),
                    ),
                    ProfileFailure(isOffline: true) => OfflineModeWidget(
                      onRetry: retry,
                    ),
                    ProfileFailure() => ErrorScreen(onRetry: retry),
                    ProfileLoaded() => _InfoContent(
                      profile: state.profile,
                      isSendingReset: state.isSendingReset,
                    ),
                  };
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoContent extends StatelessWidget {
  const _InfoContent({required this.profile, required this.isSendingReset});

  final UserProfile profile;
  final bool isSendingReset;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProfileCubit>();
    void edit() => context.pushNamed(Routes.editProfileScreen);

    return ListView(
      padding: .fromLTRB(16.w, 16.h, 16.w, 24.h),
      children: [
        ProfileSectionCard(
          title: "البيانات الأساسية",
          children: [
            ProfileTile(
              icon: Icons.person_outline_rounded,
              title: "اسم المستخدم",
              subtitle: profile.name.isEmpty ? "مش متسجل" : profile.name,
              trailing: EditPenButton(tooltip: "تعديل الاسم", onPressed: edit),
            ),
            ProfileTile(
              icon: Icons.mail_outline_rounded,
              title: "البريد الإلكتروني",
              subtitle: ProfileLabels.maskEmail(profile.email),
              subtitleDirection: .ltr,
            ),
            ProfileTile(
              icon: Icons.phone_outlined,
              title: "رقم الهاتف",
              subtitle: profile.phone.isEmpty
                  ? "ضيف رقم موبايلك"
                  : ProfileLabels.maskPhone(profile.phone),
              subtitleDirection: profile.phone.isEmpty ? null : .ltr,
              trailing: EditPenButton(
                tooltip: "تعديل رقم الهاتف",
                onPressed: edit,
              ),
            ),
            ProfileTile(
              icon: Icons.key_outlined,
              title: "كلمة المرور",
              subtitle: profile.canChangePassword
                  ? "••••••••"
                  : "حسابك مسجل بجوجل، فمفيش كلمة مرور",
              trailing: !profile.canChangePassword
                  ? null
                  : isSendingReset
                  ? const CupertinoActivityIndicator()
                  : EditPenButton(
                      tooltip: "تغيير كلمة المرور",
                      onPressed: cubit.sendPasswordReset,
                    ),
            ),
          ],
        ),
        verticalSpace(12),
        ProfileSectionCard(
          title: "التفضيلات",
          children: [
            ProfileTile(
              icon: Icons.notifications_none_rounded,
              title: "الإشعارات",
              subtitle: "تفعيل وإيقاف الإشعارات",
              trailing: NotificationsSwitch(
                value: profile.notificationsEnabled,
                onChanged: cubit.setNotificationsEnabled,
              ),
            ),
            const ProfileTile(
              icon: Icons.language_rounded,
              title: "اللغة المفضلة",
              subtitle: "العربية",
            ),
          ],
        ),
        verticalSpace(12),
        ProfileSectionCard(
          children: [
            ProfileTile(
              icon: Icons.logout_rounded,
              title: "تسجيل الخروج",
              subtitle: "تسجيل خروج من حسابك",
              onTap: () => context.pushNamed(Routes.logoutScreen),
            ),
          ],
        ),
      ],
    );
  }
}
