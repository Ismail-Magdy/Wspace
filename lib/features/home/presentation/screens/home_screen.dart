import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:skeletonizer/skeletonizer.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/widgets/empty_state_widget.dart";
import "package:wspace/core/widgets/error_screen.dart";
import "package:wspace/core/widgets/offline_mode_widget.dart";
import "package:wspace/features/home/domain/entities/home_profile.dart";
import "package:wspace/features/home/domain/entities/promo_banner.dart";
import "package:wspace/core/firebase/workspace.dart";
import "package:wspace/features/home/domain/entities/workspace_category.dart";
import "package:wspace/features/home/presentation/cubit/home_cubit.dart";
import "package:wspace/features/home/presentation/cubit/home_state.dart";
import "package:wspace/features/home/presentation/widgets/category_chips.dart";
import "package:wspace/core/widgets/governorate_picker_sheet.dart";
import "package:wspace/features/home/presentation/widgets/home_header.dart";
import "package:wspace/features/home/presentation/widgets/home_search_bar.dart";
import "package:wspace/features/home/presentation/widgets/home_skeleton_data.dart";
import "package:wspace/features/home/presentation/widgets/points_card.dart";
import "package:wspace/features/home/presentation/widgets/promo_banner_carousel.dart";
import "package:wspace/features/home/presentation/widgets/section_title.dart";
import "package:wspace/core/widgets/workspace_card.dart";

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final cubit = context.read<HomeCubit>();
        return switch (state) {
          HomeOffline() => OfflineModeWidget(onRetry: cubit.retry),
          HomeError() => ErrorScreen(onRetry: cubit.retry),
          HomeLoading() => Skeletonizer(
            child: _HomeContent(
              governorate: state.governorate,
              profile: HomeSkeletonData.profile,
              banners: HomeSkeletonData.banners,
              category: WorkspaceCategory.all,
              workspaces: HomeSkeletonData.workspaces,
            ),
          ),
          HomeLoaded() => _HomeContent(
            governorate: state.governorate,
            profile: state.profile,
            banners: state.banners,
            category: state.category,
            workspaces: state.visibleWorkspaces,
          ),
        };
      },
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({
    required this.governorate,
    required this.profile,
    required this.banners,
    required this.category,
    required this.workspaces,
  });

  final String governorate;
  final HomeProfile? profile;
  final List<PromoBanner> banners;
  final WorkspaceCategory category;
  final List<Workspace> workspaces;

  Future<void> _pickGovernorate(BuildContext context) async {
    final cubit = context.read<HomeCubit>();
    final picked = await showGovernoratePicker(context, selected: governorate);
    if (picked != null) {
      await cubit.changeGovernorate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primaryColor,
          onRefresh: cubit.refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: .stretch,
                  children: [
                    verticalSpace(12),
                    HomeHeader(
                      profile: profile,
                      governorate: governorate,
                      onGovernorateTap: () => _pickGovernorate(context),
                    ),
                    verticalSpace(18),
                    HomeSearchBar(
                      onTap: () => context.pushNamed(Routes.searchScreen),
                    ),
                    verticalSpace(16),
                    CategoryChips(
                      selected: category,
                      onSelected: cubit.selectCategory,
                    ),
                    if (banners.isNotEmpty) ...[
                      verticalSpace(20),
                      PromoBannerCarousel(banners: banners),
                    ],
                    verticalSpace(24),
                    const SectionTitle(title: "نشاطك"),
                    verticalSpace(12),
                    PointsCard(
                      points: profile?.points ?? 0,
                      onTap: () => context.pushNamed(Routes.pointsScreen),
                    ),
                    verticalSpace(24),
                    const SectionTitle(title: "أماكن قريبة منك"),
                    verticalSpace(12),
                  ],
                ),
              ),
              if (workspaces.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyStateWidget(
                    icon: Icons.location_city_rounded,
                    message: category == WorkspaceCategory.all
                        ? "لا توجد أماكن متاحة في $governorate حالياً"
                        : "لا توجد أماكن من نوع «${category.label}» حالياً",
                    subtitle: "جرّب محافظة تانية أو اسحب الشاشة للتحديث",
                  ),
                )
              else
                SliverPadding(
                  padding: .symmetric(horizontal: 20.w),
                  sliver: SliverList.separated(
                    itemCount: workspaces.length,
                    separatorBuilder: (_, _) => verticalSpace(16),
                    itemBuilder: (_, index) => WorkspaceCard(
                      key: ValueKey(workspaces[index].id),
                      workspace: workspaces[index],
                    ),
                  ),
                ),
              SliverToBoxAdapter(
                child: verticalSpace(AppConstants.floatingNavBarClearance),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
