import 'package:flutter/material.dart';

class ResponsiveHelper {
  final BuildContext context;
  ResponsiveHelper(this.context);

  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;
  double get aspectRatio => MediaQuery.of(context).size.aspectRatio;
  Orientation get orientation => MediaQuery.of(context).orientation;
  bool get isPortrait => orientation == Orientation.portrait;
  bool get isLandscape => orientation == Orientation.landscape;
  EdgeInsets get padding => MediaQuery.of(context).padding;
  EdgeInsets get viewInsets => MediaQuery.of(context).viewInsets;

  /// Mobile phone / compact viewport (< 600px)
  bool get isMobile => screenWidth < 600;

  /// Tablet / compact desktop split viewport (600px - 1023px)
  bool get isTablet => screenWidth >= 600 && screenWidth < 1024;

  /// Desktop / wide viewport (>= 1024px)
  bool get isDesktop => screenWidth >= 1024;

  DeviceSize get deviceSize {
    if (screenWidth < 400) return DeviceSize.small;
    if (screenWidth < 600) return DeviceSize.mobile;
    if (screenWidth < 840) return DeviceSize.tablet;
    if (screenWidth < 1024) return DeviceSize.largeTablet;
    return DeviceSize.desktop;
  }

  double responsiveFontSize(double baseSize) {
    final scale = screenWidth / 400;
    return baseSize * scale.clamp(0.85, 1.25);
  }

  EdgeInsets responsivePadding({
    double mobile = 16,
    double tablet = 24,
    double desktop = 32,
  }) {
    final p = isMobile ? mobile : (isTablet ? tablet : desktop);
    return EdgeInsets.all(p);
  }

  double get horizontalPadding => isMobile ? 16 : (isTablet ? 24 : 32);

  int get gridColumns {
    if (screenWidth < 520) return 2;
    if (screenWidth < 840) return 3;
    return 4;
  }

  double getItemWidth(double containerWidth, {int cols = 2}) {
    return (containerWidth - (cols - 1) * 12) / cols;
  }

  double get keyboardHeight => viewInsets.bottom;
  bool get isKeyboardVisible => keyboardHeight > 0;
  EdgeInsets get safeAreaPadding => padding;

  double getSafeArea(BoxSide side) {
    switch (side) {
      case BoxSide.top:
        return padding.top;
      case BoxSide.bottom:
        return padding.bottom;
      case BoxSide.left:
        return padding.left;
      case BoxSide.right:
        return padding.right;
    }
  }

  double scale(
    double size, {
    double mobileMultiplier = 1,
    double desktopMultiplier = 1.15,
  }) {
    if (isMobile) return size * mobileMultiplier;
    return size * desktopMultiplier;
  }
}

enum DeviceSize { small, mobile, tablet, largeTablet, desktop }

enum BoxSide { top, bottom, left, right }

extension ResponsiveContext on BuildContext {
  ResponsiveHelper get responsive => ResponsiveHelper(this);
  bool get isMobile => ResponsiveHelper(this).isMobile;
  bool get isTablet => ResponsiveHelper(this).isTablet;
  bool get isDesktop => ResponsiveHelper(this).isDesktop;
  double get screenWidth => ResponsiveHelper(this).screenWidth;
  double get screenHeight => ResponsiveHelper(this).screenHeight;
}
