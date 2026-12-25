import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:skeletonizer/skeletonizer.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/features/home/domain/entities/promo_banner.dart";
import "package:wspace/core/widgets/network_photo.dart";

/// Swipeable Offers. Each Opens The Workspace It Promotes.
class PromoBannerCarousel extends StatefulWidget {
  const PromoBannerCarousel({super.key, required this.banners});

  final List<PromoBanner> banners;

  @override
  State<PromoBannerCarousel> createState() => _PromoBannerCarouselState();
}

class _PromoBannerCarouselState extends State<PromoBannerCarousel> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banners = widget.banners;

    return Column(
      children: [
        SizedBox(
          height: 150.h,
          child: PageView.builder(
            controller: _controller,
            itemCount: banners.length,
            onPageChanged: (page) => setState(() => _page = page),
            itemBuilder: (context, index) {
              final banner = banners[index];
              return Padding(
                padding: .symmetric(horizontal: 20.w),
                child: Semantics(
                  button: banner.linkedWorkspaceId.isNotEmpty,
                  label: banner.linkedWorkspaceName,
                  child: GestureDetector(
                    onTap: banner.linkedWorkspaceId.isEmpty
                        ? null
                        : () => context.pushNamed(
                            Routes.workspaceDetailsScreen,
                            arguments: banner.linkedWorkspaceId,
                          ),
                    child: ClipRRect(
                      borderRadius: .circular(16.r),
                      child: Skeleton.replace(
                        child: NetworkPhoto(url: banner.imageUrl),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (banners.length > 1) ...[
          verticalSpace(10),
          Row(
            mainAxisAlignment: .center,
            children: [
              for (var index = 0; index < banners.length; index++)
                AnimatedContainer(
                  duration: AppConstants.animationDuration,
                  margin: .symmetric(horizontal: 3.w),
                  width: index == _page ? 18.w : 6.w,
                  height: 6.h,
                  decoration: BoxDecoration(
                    color: index == _page
                        ? AppColors.primaryColor
                        : AppColors.inactiveIndicator,
                    borderRadius: .circular(6.r),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
