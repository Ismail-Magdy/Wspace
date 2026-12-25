import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/empty_state_widget.dart";
import "package:wspace/features/home/domain/entities/suggested_city.dart";
import "package:wspace/features/home/presentation/widgets/network_photo.dart";
import "package:wspace/features/home/presentation/widgets/section_title.dart";

/// Before Searching: Recent Searches And Suggested Cities.
class SearchBrowseView extends StatelessWidget {
  const SearchBrowseView({
    super.key,
    required this.recentSearches,
    required this.suggestedCities,
    required this.onRecentTap,
    required this.onClearRecent,
    required this.onCityTap,
  });

  final List<String> recentSearches;
  final List<SuggestedCity> suggestedCities;
  final ValueChanged<String> onRecentTap;
  final VoidCallback onClearRecent;
  final ValueChanged<String> onCityTap;

  @override
  Widget build(BuildContext context) {
    if (recentSearches.isEmpty && suggestedCities.isEmpty) {
      return const Center(
        child: EmptyStateWidget(
          icon: Icons.travel_explore_rounded,
          message: "ابدأ دوّر على المكان المناسب ليك",
          subtitle: "اكتب اسم المكان أو المدينة أو العنوان",
        ),
      );
    }

    return ListView(
      padding: .only(top: 12.h, bottom: 24.h),
      children: [
        if (recentSearches.isNotEmpty) ...[
          SectionTitle(
            title: "أماكن بحثت عنها",
            trailing: TextButton(
              onPressed: onClearRecent,
              child: Text(
                "مسح الكل",
                style: AppFonts.bodyMedium.copyWith(color: AppColors.errorRed),
              ),
            ),
          ),
          for (final term in recentSearches)
            ListTile(
              contentPadding: .symmetric(horizontal: 20.w),
              leading: const Icon(Icons.history_rounded, color: AppColors.grey),
              title: Text(
                term,
                maxLines: 1,
                overflow: .ellipsis,
                style: AppFonts.bodyLarge,
              ),
              trailing: Icon(
                Icons.north_west_rounded,
                size: 18.sp,
                color: AppColors.grey,
              ),
              onTap: () => onRecentTap(term),
            ),
          verticalSpace(16),
        ],
        if (suggestedCities.isNotEmpty) ...[
          const SectionTitle(title: "أماكن مقترحة"),
          verticalSpace(12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: .symmetric(horizontal: 20.w),
            itemCount: suggestedCities.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12.h,
              crossAxisSpacing: 12.w,
              childAspectRatio: 1.25,
            ),
            itemBuilder: (_, index) => _CityCard(
              city: suggestedCities[index],
              onTap: () => onCityTap(suggestedCities[index].name),
            ),
          ),
        ],
      ],
    );
  }
}

class _CityCard extends StatelessWidget {
  const _CityCard({required this.city, required this.onTap});

  final SuggestedCity city;
  final VoidCallback onTap;

  static const double _shadeAlpha = 0.7;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: city.name,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: .circular(16.r),
          child: Stack(
            fit: .expand,
            children: [
              NetworkPhoto(url: city.imageUrl),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: .topCenter,
                    end: .bottomCenter,
                    colors: [
                      AppColors.navy.withValues(alpha: 0),
                      AppColors.navy.withValues(alpha: _shadeAlpha),
                    ],
                  ),
                ),
              ),
              PositionedDirectional(
                start: 12.w,
                end: 12.w,
                bottom: 10.h,
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      city.name,
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: AppFonts.labelLarge,
                    ),
                    Text(
                      city.workspaceCount == 1
                          ? "مكان واحد"
                          : "${city.workspaceCount} أماكن",
                      style: AppFonts.bodySmall.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
