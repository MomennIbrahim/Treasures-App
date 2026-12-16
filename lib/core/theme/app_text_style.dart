import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/constance/app_keys.dart';

abstract class AppTextStyles {
  static String get fontFamily =>
      AppConstance.currentLanguage == 'en' ? 'Roboto' : 'Cairo';

  // 24px
  static TextStyle get text24Bold => TextStyle(
    fontSize: 24.sp,
    fontWeight: FontWeight.w700,
    fontFamily: fontFamily,
  );

  // 18px
  static TextStyle get text18Bold => TextStyle(
    fontSize: 18.sp,
    fontWeight: FontWeight.w700,
    fontFamily: fontFamily,
  );

  // 16px
  static TextStyle get text16Regular => TextStyle(
    fontSize: 16.sp,
    fontWeight: FontWeight.w400,
    fontFamily: fontFamily,
  );
  static TextStyle get text16Bold => TextStyle(
    fontSize: 16.sp,
    fontWeight: FontWeight.w700,
    fontFamily: fontFamily,
  );

  // 14px
  static TextStyle get text14Bold => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w700,
    fontFamily: fontFamily,
  );

  static TextStyle get text14Regular => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w400,
    fontFamily: fontFamily,
  );

  // 12px
  static TextStyle get text12Bold => TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.w700,
    fontFamily: fontFamily,
  );

  static TextStyle get text12Regular => TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.w400,
    fontFamily: fontFamily,
  );

  // 10px
  static TextStyle get text10Bold => TextStyle(
    fontSize: 10.sp,
    fontWeight: FontWeight.w700,
    fontFamily: fontFamily,
  );

  static TextStyle get text10Regular => TextStyle(
    fontSize: 10.sp,
    fontWeight: FontWeight.w400,
    fontFamily: fontFamily,
  );
}
