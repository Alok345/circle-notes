import 'package:flutter/material.dart';

/// Responsive helper — use instead of hardcoded pixel values
/// Usage: context.rw(0.5) → 50% of screen width
///        R.sp(14) → scaled font size
///        R.pad(context) → responsive padding
extension ResponsiveContext on BuildContext {
  double get screenW => MediaQuery.sizeOf(this).width;
  double get screenH => MediaQuery.sizeOf(this).height;

  /// Fraction of screen width
  double rw(double fraction) => screenW * fraction;

  /// Fraction of screen height
  double rh(double fraction) => screenH * fraction;

  /// Responsive horizontal padding (scales with screen width)
  EdgeInsets get hPad => EdgeInsets.symmetric(horizontal: screenW * 0.04);

  /// Responsive font scale factor
  double get textScale => MediaQuery.textScalerOf(this).scale(1.0);

  bool get isSmallScreen => screenW < 360;
  bool get isMediumScreen => screenW >= 360 && screenW < 600;
  bool get isLargeScreen => screenW >= 600;
}

class R {
  R._();

  /// Scaled spacing — base value scales with screen
  static double sp(BuildContext ctx, double base) {
    final w = MediaQuery.sizeOf(ctx).width;
    if (w < 360) return base * 0.88;
    if (w >= 600) return base * 1.1;
    return base;
  }

  /// Responsive padding
  static EdgeInsets padding(BuildContext ctx, {
    double? h,
    double? v,
    double? all,
    double? top,
    double? bottom,
    double? left,
    double? right,
  }) {
    final w = MediaQuery.sizeOf(ctx).width;
    final scale = w < 360 ? 0.85 : (w >= 600 ? 1.12 : 1.0);
    if (all != null) return EdgeInsets.all(all * scale);
    return EdgeInsets.only(
      left: (left ?? h ?? 0) * scale,
      right: (right ?? h ?? 0) * scale,
      top: (top ?? v ?? 0) * scale,
      bottom: (bottom ?? v ?? 0) * scale,
    );
  }

  /// Responsive icon size
  static double iconSize(BuildContext ctx, double base) {
    final w = MediaQuery.sizeOf(ctx).width;
    return base * (w < 360 ? 0.88 : w >= 600 ? 1.1 : 1.0);
  }

  /// Responsive border radius
  static BorderRadius radius(BuildContext ctx, double base) {
    final w = MediaQuery.sizeOf(ctx).width;
    return BorderRadius.circular(base * (w < 360 ? 0.88 : 1.0));
  }

  /// Fraction of screen width
  static double rw(BuildContext ctx, double fraction) =>
      MediaQuery.sizeOf(ctx).width * fraction;

  /// Fraction of screen height
  static double rh(BuildContext ctx, double fraction) =>
      MediaQuery.sizeOf(ctx).height * fraction;
}
