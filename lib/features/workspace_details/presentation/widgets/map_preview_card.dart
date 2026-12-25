import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:url_launcher/url_launcher.dart";
import "package:wspace/core/helpers/constants/app_assets.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";

/// A Drawn Map Preview With The Address. Workspaces Store A Google Maps Link
/// Rather Than Coordinates, So Tapping Opens It In The Maps App.
class MapPreviewCard extends StatelessWidget {
  const MapPreviewCard({
    super.key,
    required this.title,
    required this.location,
    required this.mapsUrl,
  });

  final String title;
  final String location;
  final String mapsUrl;

  Future<void> _openMap(BuildContext context) async {
    final uri = Uri.tryParse(mapsUrl);
    final opened =
        uri != null &&
        uri.hasScheme &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("تعذر فتح الخريطة، جرّب تاني")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasLink = mapsUrl.isNotEmpty;

    return Semantics(
      button: hasLink,
      label: "الموقع على الخريطة",
      child: GestureDetector(
        onTap: hasLink ? () => _openMap(context) : null,
        child: ClipRRect(
          borderRadius: .circular(16.r),
          child: SizedBox(
            height: 150.h,
            child: Stack(
              fit: .expand,
              children: [
                const CustomPaint(painter: _StreetsPainter()),
                Align(
                  alignment: const Alignment(0, -0.35),
                  child: SvgPicture.asset(AppAssets.locationPin, width: 32.w),
                ),
                PositionedDirectional(
                  start: 10.w,
                  end: 10.w,
                  bottom: 10.h,
                  child: _LocationStrip(
                    title: title,
                    location: location,
                    hasLink: hasLink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LocationStrip extends StatelessWidget {
  const _LocationStrip({
    required this.title,
    required this.location,
    required this.hasLink,
  });

  final String title;
  final String location;
  final bool hasLink;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: .circular(12.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              mainAxisSize: .min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: AppFonts.bodyMedium.copyWith(color: AppColors.black),
                ),
                Text(
                  location,
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: AppFonts.bodySmall,
                ),
              ],
            ),
          ),
          if (hasLink) ...[
            horizontalSpace(8),
            Icon(
              Icons.open_in_new_rounded,
              size: 18.sp,
              color: AppColors.secondaryColor,
            ),
          ],
        ],
      ),
    );
  }
}

/// Light Streets On A Map-Like Background.
class _StreetsPainter extends CustomPainter {
  const _StreetsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.mapLand);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.62,
          size.height * 0.08,
          size.width * 0.3,
          size.height * 0.4,
        ),
        const Radius.circular(12),
      ),
      Paint()..color = AppColors.mapPark,
    );

    final road = Paint()
      ..color = AppColors.white
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    const lanes = 4;
    for (var i = 1; i <= lanes; i++) {
      final x = size.width * i / (lanes + 1);
      canvas.drawLine(Offset(x - 18, 0), Offset(x + 18, size.height), road);
      final y = size.height * i / (lanes + 1);
      canvas.drawLine(Offset(0, y), Offset(size.width, y - 10), road);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
