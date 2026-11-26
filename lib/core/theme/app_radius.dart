import 'package:flutter/material.dart';

/// Corner radii recurring throughout the Crave iOS design reference.
abstract final class AppRadius {
  static const double small = 10;
  static const double medium = 16;
  static const double card = 24;
  static const double large = 30;
  static const double button = 27;
  static const double pill = 99;
  static const double sheet = 38;
  static const double screen = 48;

  static const BorderRadius smallShape = BorderRadius.all(
    Radius.circular(small),
  );
  static const BorderRadius mediumShape = BorderRadius.all(
    Radius.circular(medium),
  );
  static const BorderRadius cardShape = BorderRadius.all(Radius.circular(card));
  static const BorderRadius buttonShape = BorderRadius.all(
    Radius.circular(button),
  );
  static const BorderRadius sheetShape = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
}
