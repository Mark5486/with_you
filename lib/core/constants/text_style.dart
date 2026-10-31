import 'package:flutter/material.dart';

abstract final class AppFonts {
  static const String primary = 'Cairo';
}

abstract final class AppFontSizes {

  static const double fontSmall = 14;
  static const double fontMedium = 16;
  static const double fontLarge = 18;
  static const double fontExtraLarge = 22;
  static const double fontDisplay = 44;


  static const double fontReader = 24;
}

abstract final class AppTextStyles {

  static const TextStyle appName = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.fontDisplay,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );
  static const TextStyle appTagline = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.fontLarge,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );


  static const TextStyle screenTitle = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.fontExtraLarge,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );
  static const TextStyle sectionTitle = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.fontLarge,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );


  static const TextStyle readerText = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.fontReader,
    fontWeight: FontWeight.w500,
    height: 1.6,
  );


  static const TextStyle body = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.fontLarge,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );
  static const TextStyle bodySecondary = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.fontMedium,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );


  static const TextStyle button = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.fontLarge,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );


  static const TextStyle status = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.fontLarge,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.fontSmall,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );
}
