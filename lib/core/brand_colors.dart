import 'dart:ui';

/// Brand palette from docs/ui-design/brand-colors.md.
import 'package:flutter/painting.dart';

abstract final class BrandColors {
  /// Warm paper white, softer than pure white for long reading sessions.
  static const background = Color(0xFFF4F1EA);

  /// Deep ink, high contrast on the background.
  static const text = Color(0xFF1F2A33);

  /// Petrol teal: the frame colour of the glasses, used for buttons and chips.
  static const accent1 = Color(0xFF1B4D5C);

  /// Highlighter amber: the skim lines, used for match highlights and emphasis.
  static const accent2 = Color(0xFFF4B223);
}
