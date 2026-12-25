extension DoubleExtension on double {
  /// "40" For Whole Amounts, Otherwise Up To Two Decimals Like "37.5".
  String get toAmountText {
    if (this % 1 == 0) {
      return toInt().toString();
    }
    final fixed = toStringAsFixed(2);
    return fixed.endsWith("0") ? fixed.substring(0, fixed.length - 1) : fixed;
  }

  String get toPriceText => "$toAmountText ج.م";
}
