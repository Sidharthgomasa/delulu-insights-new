import 'package:flutter/material.dart';


class AppTheme {
static ThemeData darkTheme = ThemeData(
brightness: Brightness.dark,
scaffoldBackgroundColor: const Color(0xFF0F0F1A),
primaryColor: Colors.pink,
fontFamily: 'Poppins',
elevatedButtonTheme: ElevatedButtonThemeData(
style: ElevatedButton.styleFrom(
backgroundColor: Colors.pink,
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
),
),
);
}