import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/theming/app_colors.dart";

/// Lets Shared Screens Show The Favorite Heart Without Importing The
/// Favorites Feature. The App Places It Above The Navigator With A Builder
/// That Returns The Live Heart For A Workspace.
class FavoriteButtonScope extends InheritedWidget {
  const FavoriteButtonScope({
    super.key,
    required this.builder,
    required super.child,
  });

  final Widget Function(String workspaceId) builder;

  /// The Heart For [workspaceId], Or Null When No Scope Is Provided.
  static Widget? buttonFor(BuildContext context, String workspaceId) {
    if (workspaceId.isEmpty) {
      return null;
    }
    return context
        .getInheritedWidgetOfExactType<FavoriteButtonScope>()
        ?.builder(workspaceId);
  }

  @override
  bool updateShouldNotify(FavoriteButtonScope oldWidget) =>
      builder != oldWidget.builder;
}

/// The Round Heart Drawn Over Workspace Photos.
class FavoriteToggle extends StatelessWidget {
  const FavoriteToggle({
    super.key,
    required this.isFavorite,
    required this.onTap,
  });

  final bool isFavorite;
  final VoidCallback onTap;

  static const double _badgeAlpha = 0.92;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: isFavorite,
      label: isFavorite ? "شيل من المفضلة" : "أضف للمفضلة",
      child: GestureDetector(
        onTap: onTap,
        behavior: .opaque,
        child: Container(
          padding: .all(6.r),
          decoration: BoxDecoration(
            shape: .circle,
            color: AppColors.white.withValues(alpha: _badgeAlpha),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Icon(
              isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              key: ValueKey(isFavorite),
              size: 20.sp,
              color: isFavorite ? AppColors.secondaryColor : AppColors.darkGrey,
            ),
          ),
        ),
      ),
    );
  }
}
