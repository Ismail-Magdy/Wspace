import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/network_photo.dart";

class PhotoViewerArgs {
  const PhotoViewerArgs({required this.urls, this.initialIndex = 0});

  final List<String> urls;
  final int initialIndex;
}

/// Full-Screen Swipeable Photos With Pinch To Zoom.
class PhotoViewerScreen extends StatefulWidget {
  const PhotoViewerScreen({super.key, required this.args});

  final PhotoViewerArgs args;

  @override
  State<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends State<PhotoViewerScreen> {
  late final PageController _controller = PageController(
    initialPage: widget.args.initialIndex,
  );
  late int _index = widget.args.initialIndex;

  static const double _maxZoom = 4;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final urls = widget.args.urls;
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: urls.length,
              onPageChanged: (index) => setState(() => _index = index),
              itemBuilder: (_, index) => InteractiveViewer(
                maxScale: _maxZoom,
                child: Center(
                  child: NetworkPhoto(url: urls[index], fit: BoxFit.contain),
                ),
              ),
            ),
            PositionedDirectional(
              top: 8.h,
              end: 8.w,
              child: IconButton(
                tooltip: "إغلاق",
                onPressed: () => context.pop(),
                icon: const Icon(Icons.close_rounded, color: AppColors.white),
              ),
            ),
            PositionedDirectional(
              top: 20.h,
              start: 20.w,
              child: Text(
                "${_index + 1} / ${urls.length}",
                style: AppFonts.bodyMedium.copyWith(color: AppColors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
