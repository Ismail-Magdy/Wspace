import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:image_picker/image_picker.dart";
import "package:skeletonizer/skeletonizer.dart";
import "package:wspace/core/helpers/constants/app_assets.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/curved_header.dart";
import "package:wspace/core/widgets/error_screen.dart";
import "package:wspace/core/widgets/offline_mode_widget.dart";
import "package:wspace/features/profile/domain/entities/user_profile.dart";
import "package:wspace/features/profile/presentation/cubit/profile_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/profile_state.dart";
import "package:wspace/features/profile/presentation/widgets/points_balance_card.dart";
import "package:wspace/features/profile/presentation/widgets/profile_avatar.dart";
import "package:wspace/features/profile/presentation/widgets/profile_notice_listener.dart";
import "package:wspace/features/profile/presentation/widgets/profile_section_card.dart";
import "package:wspace/features/profile/presentation/widgets/profile_skeleton_data.dart";
import "package:wspace/features/profile/presentation/widgets/support_sheet.dart";

/// The حسابي Tab: Photo, Name, Points, And The Account Menu.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileNoticeListener(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            void retry() => context.read<ProfileCubit>().start();
            return switch (state) {
              ProfileLoading() => const Skeletonizer(
                child: _ProfileContent(
                  profile: ProfileSkeletonData.profile,
                  isUploadingPhoto: false,
                ),
              ),
              ProfileFailure(isOffline: true) => OfflineModeWidget(
                onRetry: retry,
              ),
              ProfileFailure() => ErrorScreen(onRetry: retry),
              ProfileLoaded() => _ProfileContent(
                profile: state.profile,
                isUploadingPhoto: state.isUploadingPhoto,
              ),
            };
          },
        ),
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({
    required this.profile,
    required this.isUploadingPhoto,
  });

  final UserProfile profile;
  final bool isUploadingPhoto;

  Future<void> _pickPhoto(BuildContext context) async {
    final cubit = context.read<ProfileCubit>();
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: AppConstants.avatarMaxSize.toDouble(),
      maxHeight: AppConstants.avatarMaxSize.toDouble(),
      imageQuality: AppConstants.avatarImageQuality,
    );
    if (picked != null) {
      await cubit.updatePhoto(await picked.readAsBytes());
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: .only(bottom: AppConstants.floatingNavBarClearance.h),
      children: [
        CurvedHeader(
          child: Row(
            children: [
              ProfileAvatar(
                photoUrl: profile.photoUrl,
                isUploading: isUploadingPhoto,
                onEdit: () => _pickPhoto(context),
              ),
              horizontalSpace(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      profile.name.isEmpty ? "أهلاً بيك" : profile.name,
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: AppFonts.titleLarge,
                    ),
                    verticalSpace(2),
                    Text(
                      profile.email,
                      maxLines: 1,
                      overflow: .ellipsis,
                      textDirection: .ltr,
                      style: AppFonts.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: .fromLTRB(16.w, 16.h, 16.w, 0),
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              PointsBalanceCard(
                points: profile.points,
                onTap: () => context.pushNamed(Routes.pointsScreen),
              ),
              verticalSpace(12),
              ProfileSectionCard(
                children: [
                  ProfileTile(
                    icon: Icons.person_outline_rounded,
                    title: "معلوماتي الشخصية",
                    subtitle: "عرض وتعديل بيانات حسابك",
                    trailing: const TileArrow(),
                    onTap: () => context.pushNamed(Routes.personalInfoScreen),
                  ),
                  ProfileTile(
                    icon: Icons.star_rounded,
                    title: "نقاطي ومكافآتي",
                    subtitle: "اكتشف نقاطك والمكافآت المتاحة",
                    trailing: const TileArrow(),
                    onTap: () => context.pushNamed(Routes.pointsScreen),
                  ),
                  ProfileTile(
                    svgIcon: AppAssets.helpIcon,
                    title: "المساعدة والدعم",
                    subtitle: "تواصل معانا لو واجهتك أي مشكلة",
                    trailing: const TileArrow(),
                    onTap: () => showSupportSheet(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
