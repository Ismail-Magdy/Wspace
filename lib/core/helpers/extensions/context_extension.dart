import "package:flutter/material.dart";

extension ContextExtension on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  double get screenHeight => MediaQuery.sizeOf(this).height;

  ThemeData get theme => Theme.of(this);

  TextTheme get textTheme => Theme.of(this).textTheme;

  void unfocusKeyboard() {
    FocusScope.of(this).unfocus();
  }
}
