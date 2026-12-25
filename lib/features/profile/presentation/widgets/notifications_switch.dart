import "package:flutter/material.dart";
import "package:wspace/core/theming/app_colors.dart";

/// The Navy Switch With A Yellow Knob From The Design.
class NotificationsSwitch extends StatelessWidget {
  const NotificationsSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Switch(
      value: value,
      onChanged: onChanged,
      activeThumbColor: AppColors.highlightYellow,
      activeTrackColor: AppColors.navy,
      inactiveThumbColor: AppColors.white,
      inactiveTrackColor: AppColors.lightGrey,
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.navy
            : AppColors.lightGrey,
      ),
    );
  }
}
