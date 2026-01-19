import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/upload_screen.dart';


void main() => runApp(const DeluluInsightsApp());


class DeluluInsightsApp extends StatelessWidget {
const DeluluInsightsApp({super.key});


@override
Widget build(BuildContext context) {
return MaterialApp(
debugShowCheckedModeBanner: false,
title: 'Delulu Insights',
theme: AppTheme.darkTheme,
home: const UploadScreen(),
);
}
}