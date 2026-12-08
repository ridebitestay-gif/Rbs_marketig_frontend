import 'package:flutter/material.dart';

/// Responsive breakpoint helpers ensuring zero overlap across Phone, Tablet, and Desktop.
class Responsive {
  Responsive._();

  static const double mobileBreakpoint = 700;
  static const double desktopBreakpoint = 1100;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobileBreakpoint;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= mobileBreakpoint && w < desktopBreakpoint;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktopBreakpoint;

  static EdgeInsets pagePadding(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w < mobileBreakpoint) {
      return const EdgeInsets.fromLTRB(14, 14, 14, 24);
    }
    if (w < desktopBreakpoint) {
      return const EdgeInsets.fromLTRB(20, 18, 20, 28);
    }
    return const EdgeInsets.fromLTRB(24, 20, 24, 32);
  }

  static int gridColumns(
    BuildContext context, {
    int mobile = 1,
    int tablet = 2,
    int desktop = 4,
  }) {
    final w = MediaQuery.sizeOf(context).width;
    if (w < mobileBreakpoint) return mobile;
    if (w < desktopBreakpoint) return tablet;
    return desktop;
  }

  /// Responsive dialog width clamped cleanly within viewport width.
  static double dialogWidth(BuildContext context, {double maxWidth = 560}) {
    final screenW = MediaQuery.sizeOf(context).width;
    final available = screenW - 32;
    return available < maxWidth ? available : maxWidth;
  }
}
