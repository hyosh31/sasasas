import 'package:flutter/material.dart';

class Responsive {
  // Get screen width percentage
  static double width(double percentage, BuildContext context) {
    return MediaQuery.of(context).size.width * (percentage / 100);
  }

  // Get screen height percentage
  static double height(double percentage, BuildContext context) {
    return MediaQuery.of(context).size.height * (percentage / 100);
  }

  // Get responsive font size
  static double fontSize(double size, BuildContext context) {
    // Base on screen width (375 is standard mobile width)
    return MediaQuery.of(context).size.width * (size / 375);
  }

  // Check if device is tablet
  static bool isTablet(BuildContext context) {
    return MediaQuery.of(context).size.shortestSide >= 600;
  }

  // Check if device is landscape
  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }

  // Get responsive value based on device type
  static double getResponsiveValue({
    required BuildContext context,
    required double mobile,
    required double tablet,
  }) {
    return isTablet(context) ? tablet : mobile;
  }

  // Get responsive padding
  static EdgeInsets getResponsivePadding(BuildContext context) {
    if (isTablet(context)) {
      return EdgeInsets.symmetric(
        horizontal: width(8, context),
        vertical: height(2, context),
      );
    } else {
      return EdgeInsets.symmetric(
        horizontal: width(4, context),
        vertical: height(1.5, context),
      );
    }
  }
}

// Optional: SizeConfig for more advanced responsive design
class SizeConfig {
  static late MediaQueryData _mediaQueryData;
  static late double screenWidth;
  static late double screenHeight;
  static late double blockSizeHorizontal;
  static late double blockSizeVertical;
  static late double safeAreaHorizontal;
  static late double safeAreaVertical;
  static late double safeBlockHorizontal;
  static late double safeBlockVertical;

  void init(BuildContext context) {
    _mediaQueryData = MediaQuery.of(context);
    screenWidth = _mediaQueryData.size.width;
    screenHeight = _mediaQueryData.size.height;
    blockSizeHorizontal = screenWidth / 100;
    blockSizeVertical = screenHeight / 100;

    safeAreaHorizontal = _mediaQueryData.padding.left +
        _mediaQueryData.padding.right;
    safeAreaVertical = _mediaQueryData.padding.top +
        _mediaQueryData.padding.bottom;
    safeBlockHorizontal = (screenWidth - safeAreaHorizontal) / 100;
    safeBlockVertical = (screenHeight - safeAreaVertical) / 100;
  }
}