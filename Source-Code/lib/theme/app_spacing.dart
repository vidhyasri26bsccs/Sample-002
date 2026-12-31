import 'package:material_ui/material_ui.dart';

/// Spacing and shape tokens shared across the CaregiverCare theme.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  static const double cardCorner = 20;

  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: md,
    vertical: md,
  );

  static final BorderRadius cardRadius = BorderRadius.circular(cardCorner);

  static final ShapeBorder cardShape = RoundedRectangleBorder(
    borderRadius: cardRadius,
  );
}
