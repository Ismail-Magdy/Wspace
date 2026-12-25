import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:skeletonizer/skeletonizer.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/theming/font_weight_helper.dart";
import "package:wspace/features/home/domain/entities/workspace.dart";
import "package:wspace/features/home/presentation/widgets/network_photo.dart";

/// Shared By The Home List And The Search Results.
class WorkspaceCard extends StatefulWidget {
  const WorkspaceCard({super.key, required this.workspace});

  final Workspace workspace;

  @override
  State<WorkspaceCard> createState() => _WorkspaceCardState();
}

class _WorkspaceCardState extends State<WorkspaceCard> {
  // Local Only Until The Favorites Feature Stores It
  bool _isFavorite = false;

  static const double _shadowAlpha = 0.06;
  static const double _badgeAlpha = 0.92;

  void _openDetails() {
    context.pushNamed(
      Routes.workspaceDetailsScreen,
      arguments: widget.workspace.name,
    );
  }

  @override
  Widget build(BuildContext context) {
    final workspace = widget.workspace;
    final radius = BorderRadius.circular(16.r);

    return Material(
      color: AppColors.white,
      borderRadius: radius,
      shadowColor: AppColors.black.withValues(alpha: _shadowAlpha),
      elevation: 6,
      child: InkWell(
        borderRadius: radius,
        onTap: _openDetails,
        child: Column(
          crossAxisAlignment: .start,
          children: [
            ClipRRect(
              borderRadius: .vertical(top: Radius.circular(16.r)),
              child: SizedBox(
                height: 150.h,
                width: double.infinity,
                child: Stack(
                  fit: .expand,
                  children: [
                    Skeleton.replace(
                      child: NetworkPhoto(url: workspace.imageUrl),
                    ),
                    PositionedDirectional(
                      top: 10.h,
                      start: 10.w,
                      child: _RatingBadge(rating: workspace.rating),
                    ),
                    PositionedDirectional(
                      top: 10.h,
                      end: 10.w,
                      child: _FavoriteButton(
                        isFavorite: _isFavorite,
                        onTap: () => setState(() => _isFavorite = !_isFavorite),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: .fromLTRB(14.w, 12.h, 14.w, 12.h),
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Text(
                    workspace.name,
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: AppFonts.titleMedium,
                  ),
                  verticalSpace(4),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 16.sp,
                        color: AppColors.grey,
                      ),
                      horizontalSpace(4),
                      Expanded(
                        child: Text(
                          _location(workspace),
                          maxLines: 1,
                          overflow: .ellipsis,
                          style: AppFonts.bodySmall,
                        ),
                      ),
                    ],
                  ),
                  verticalSpace(10),
                  Row(
                    children: [
                      Expanded(
                        child: _PriceText(price: workspace.minHourlyPrice),
                      ),
                      _DetailsLink(onTap: _openDetails),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _location(Workspace workspace) {
    return [
      workspace.city,
      workspace.address,
    ].where((part) => part.isNotEmpty).join("، ");
  }
}

class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(
          alpha: _WorkspaceCardState._badgeAlpha,
        ),
        borderRadius: .circular(20.r),
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          Icon(
            Icons.star_rounded,
            size: 16.sp,
            color: AppColors.highlightYellow,
          ),
          horizontalSpace(2),
          Text(
            rating.toStringAsFixed(1),
            style: AppFonts.bodySmall.copyWith(color: AppColors.black),
          ),
        ],
      ),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({required this.isFavorite, required this.onTap});

  final bool isFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: isFavorite,
      label: "المفضلة",
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: .all(6.r),
          decoration: BoxDecoration(
            shape: .circle,
            color: AppColors.white.withValues(
              alpha: _WorkspaceCardState._badgeAlpha,
            ),
          ),
          child: Icon(
            isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: 20.sp,
            color: isFavorite ? AppColors.errorRed : AppColors.darkGrey,
          ),
        ),
      ),
    );
  }
}

class _PriceText extends StatelessWidget {
  const _PriceText({required this.price});

  final double price;

  @override
  Widget build(BuildContext context) {
    if (price <= 0) {
      return const SizedBox.shrink();
    }
    final amount = price % 1 == 0
        ? price.toInt().toString()
        : price.toStringAsFixed(1);

    return Text.rich(
      TextSpan(
        style: AppFonts.bodySmall,
        children: [
          const TextSpan(text: "تبدأ من "),
          TextSpan(
            text: "$amount ج.م",
            style: AppFonts.titleMedium.copyWith(color: AppColors.primaryColor),
          ),
          const TextSpan(text: " / ساعة"),
        ],
      ),
      maxLines: 1,
      overflow: .ellipsis,
    );
  }
}

class _DetailsLink extends StatelessWidget {
  const _DetailsLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: .opaque,
      child: Row(
        mainAxisSize: .min,
        children: [
          Text(
            "التفاصيل",
            style: AppFonts.bodyMedium.copyWith(
              color: AppColors.secondaryColor,
              fontWeight: FontWeightHelper.semiBold,
            ),
          ),
          Icon(
            Icons.keyboard_double_arrow_left_rounded,
            size: 18.sp,
            color: AppColors.secondaryColor,
          ),
        ],
      ),
    );
  }
}
