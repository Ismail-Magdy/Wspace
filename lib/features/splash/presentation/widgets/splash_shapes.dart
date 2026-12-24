import "package:flutter/material.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:wspace/core/helpers/constants/app_assets.dart";

/// The Yellow Waves Slide In From Opposite Corners Wider Than Their Final Size,
/// Then Settle Tighter Toward The Corners.
class SplashShapes extends StatelessWidget {
  const SplashShapes({super.key, required this.animation});

  final Animation<double> animation;

  static const Interval _entranceInterval = Interval(
    0.30,
    0.60,
    curve: Curves.easeOutCubic,
  );
  static const Interval _settleInterval = Interval(
    0.56,
    0.82,
    curve: Curves.easeInOutCubic,
  );
  static const double _wideScale = 1.18;
  static const double _hiddenOffset = 0.6;
  static const double _topShapeAspectRatio = 412 / 497;
  static const double _bottomShapeAspectRatio = 412 / 452;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PositionedDirectional(
          top: 0,
          start: 0,
          end: 0,
          child: _buildShape(
            asset: AppAssets.splashTopShape,
            aspectRatio: _topShapeAspectRatio,
            hiddenOffset: const Offset(-_hiddenOffset, -_hiddenOffset),
            anchor: Alignment.topLeft,
          ),
        ),
        PositionedDirectional(
          bottom: 0,
          start: 0,
          end: 0,
          child: _buildShape(
            asset: AppAssets.splashBottomShape,
            aspectRatio: _bottomShapeAspectRatio,
            hiddenOffset: const Offset(_hiddenOffset, _hiddenOffset),
            anchor: Alignment.bottomRight,
          ),
        ),
      ],
    );
  }

  Widget _buildShape({
    required String asset,
    required double aspectRatio,
    required Offset hiddenOffset,
    required Alignment anchor,
  }) {
    return FadeTransition(
      opacity: animation.drive(CurveTween(curve: _entranceInterval)),
      child: SlideTransition(
        position: animation.drive(
          Tween<Offset>(
            begin: hiddenOffset,
            end: Offset.zero,
          ).chain(CurveTween(curve: _entranceInterval)),
        ),
        child: ScaleTransition(
          alignment: anchor,
          scale: animation.drive(
            Tween<double>(
              begin: _wideScale,
              end: 1,
            ).chain(CurveTween(curve: _settleInterval)),
          ),
          child: AspectRatio(
            aspectRatio: aspectRatio,
            child: SvgPicture.asset(asset, fit: .fill),
          ),
        ),
      ),
    );
  }
}
