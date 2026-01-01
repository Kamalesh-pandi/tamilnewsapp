import 'package:flutter/material.dart';

class Responsive {
  static late double screenWidth;
  static late double screenHeight;
  static late double _blockWidth;
  static late double _blockHeight;

  static late double textMultiplier;
  static late double imageSizeMultiplier;
  static late double heightMultiplier;
  static late double widthMultiplier;

  void init(BoxConstraints constraints) {
    screenWidth = constraints.maxWidth;
    screenHeight = constraints.maxHeight;

    _blockWidth = screenWidth / 100;
    _blockHeight = screenHeight / 100;

    textMultiplier = _blockHeight;
    imageSizeMultiplier = _blockWidth;
    heightMultiplier = _blockHeight;
    widthMultiplier = _blockWidth;
  }
}

extension ResponsiveDouble on num {
  /// Responsive Height
  double get h => (this / 8.12) * Responsive.heightMultiplier;

  /// Responsive Width
  double get w => (this / 3.75) * Responsive.widthMultiplier;

  /// Responsive Font Size
  double get sp => (this / 8.12) * Responsive.textMultiplier;
}
