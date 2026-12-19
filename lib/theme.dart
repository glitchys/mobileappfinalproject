import 'package:flutter/material.dart';

const Color brandGreen = Color(0xFF2E7D4F);
const Color brandDark = Color(0xFF14241C);
const Color pageGrey = Color(0xFFF4F6F5);
const Color softGrey = Color(0xFF6B7772);
const Color lineGrey = Color(0xFFE3E8E5);
const Color greenTint = Color(0xFFE6F2EB);
const Color plannedBlue = Color(0xFF3B6FB6);
const Color missedRed = Color(0xFFC0463C);
const Color redTint = Color(0xFFFBECEA);
const Color noticeTint = Color(0xFFFFF4DC);
const Color amber = Color(0xFFD1870C);

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: pageGrey,
    colorScheme: ColorScheme.light(
      primary: brandGreen,
      secondary: brandGreen,
      surface: Colors.white,
      onSurface: brandDark,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: pageGrey,
      foregroundColor: brandDark,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: brandDark,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: lineGrey),
      ),
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      titleTextStyle: TextStyle(
        color: brandDark,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      subtitleTextStyle: TextStyle(color: softGrey, fontSize: 13),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: TextStyle(color: softGrey),
      floatingLabelStyle: TextStyle(color: brandGreen),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: lineGrey),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: lineGrey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: brandGreen, width: 1.6),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: brandGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        textStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: brandGreen),
    ),
    dividerTheme: DividerThemeData(color: lineGrey, space: 1, thickness: 1),
  );
}

ButtonStyle chipStyle(bool selected) {
  return ElevatedButton.styleFrom(
    backgroundColor: selected ? brandGreen : Colors.white,
    foregroundColor: selected ? Colors.white : softGrey,
    elevation: 0,
    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    textStyle: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: BorderSide(color: selected ? brandGreen : lineGrey),
    ),
  );
}
