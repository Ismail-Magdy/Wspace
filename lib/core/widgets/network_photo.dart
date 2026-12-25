import "package:cached_network_image/cached_network_image.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/theming/app_colors.dart";

/// A Workspace Or Banner Photo With A Placeholder While Loading And When The
/// URL Is Empty Or Broken.
class NetworkPhoto extends StatelessWidget {
  const NetworkPhoto({super.key, required this.url, this.fit = BoxFit.cover});

  final String url;
  final BoxFit fit;

  static const double _placeholderAlpha = 0.08;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return const _PhotoPlaceholder(showIcon: true);
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      placeholder: (_, _) => const _PhotoPlaceholder(showIcon: false),
      errorWidget: (_, _, _) => const _PhotoPlaceholder(showIcon: true),
    );
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder({required this.showIcon});

  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.primaryColor.withValues(
        alpha: NetworkPhoto._placeholderAlpha,
      ),
      child: showIcon
          ? Center(
              child: Icon(
                Icons.image_outlined,
                size: 32.sp,
                color: AppColors.inactiveIndicator,
              ),
            )
          : const SizedBox.expand(),
    );
  }
}
