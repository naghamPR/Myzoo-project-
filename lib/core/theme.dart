import 'package:flutter/material.dart';
import 'constants.dart';
import 'package:google_fonts/google_fonts.dart';

ThemeData buildAppTheme() {
  final base = ThemeData.light();
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.background,
    primaryColor: AppColors.primary,
    primaryColorDark: AppColors.primary,
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.primary,
      secondary: AppColors.third,
    ),
    appBarTheme: const AppBarTheme(
      elevation: 1,
      backgroundColor: AppColors.background,
      centerTitle: true,
    ),

    popupMenuTheme: PopupMenuThemeData(
      color: AppColors.white,
      position: PopupMenuPosition.under,
    ),

    dropdownMenuTheme: DropdownMenuThemeData(
      menuStyle: MenuStyle(
        backgroundColor: WidgetStateProperty.all(
          AppColors.white,
        ), // لون الخلفية
        elevation: WidgetStateProperty.all(4), // ظل القائمة
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    ),

    textTheme: GoogleFonts.rubikTextTheme(),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        maximumSize: Size(300, 50),
        minimumSize: Size(300, 50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12), // <-- Radius
        ),
        // textStyle: TextStyle(fontWeight: FontWeight.bold),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );
}
