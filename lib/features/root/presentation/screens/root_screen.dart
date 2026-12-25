import "package:flutter/material.dart";
import "package:wspace/core/helpers/constants/app_assets.dart";
import "package:wspace/core/routing/route_arguments.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/widgets/base_placeholder_screen.dart";
import "package:wspace/core/widgets/exit_confirmation_wrapper.dart";
import "package:wspace/features/root/presentation/widgets/root_nav_bar.dart";

/// The Signed In Shell. Tabs Live In An IndexedStack So Each Keeps Its State
/// And Data When The User Switches Away And Back.
class RootScreen extends StatefulWidget {
  const RootScreen({
    super.key,
    required this.homeTab,
    this.initialTab = RootTab.home,
  });

  /// Built By The Router, So The Root Feature Never Imports The Home Feature.
  final Widget homeTab;
  final RootTab initialTab;

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  static final int _homeIndex = RootTab.home.index;

  static const List<RootNavItem> _items = [
    RootNavItem(
      label: "الرئيسية",
      icon: AppAssets.homeIcon,
      activeIcon: AppAssets.homeFillIcon,
    ),
    RootNavItem(
      label: "حجوزاتي",
      icon: AppAssets.calendarIcon,
      activeIcon: AppAssets.calendarFillIcon,
    ),
    RootNavItem(
      label: "المفضلة",
      icon: AppAssets.heartIcon,
      activeIcon: AppAssets.heartFillIcon,
    ),
    RootNavItem(
      label: "حسابي",
      icon: AppAssets.userIcon,
      activeIcon: AppAssets.userFillIcon,
    ),
  ];

  late int _currentIndex = widget.initialTab.index;

  void _selectTab(int index) {
    if (index != _currentIndex) {
      setState(() => _currentIndex = index);
    }
  }

  /// Back On Another Tab Returns Home First; Back On Home Asks To Exit.
  bool _handleBack() {
    if (_currentIndex == _homeIndex) {
      return false;
    }
    _selectTab(_homeIndex);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return ExitConfirmationWrapper(
      onBackPressed: _handleBack,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        extendBody: true,
        body: IndexedStack(
          index: _currentIndex,
          children: [
            widget.homeTab,
            // Placeholders Until The Bookings, Favorites, And Profile Features
            const BasePlaceholderScreen(title: "حجوزاتي"),
            const BasePlaceholderScreen(title: "المفضلة"),
            const BasePlaceholderScreen(title: "حسابي"),
          ],
        ),
        bottomNavigationBar: RootNavBar(
          items: _items,
          currentIndex: _currentIndex,
          onTap: _selectTab,
        ),
      ),
    );
  }
}
