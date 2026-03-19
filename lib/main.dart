import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'package:tallyup/features/dashboard/presentation/pages/dashboard_screen.dart';

void main() {
  runApp(const TallyUpApp());
}

class TallyUpApp extends StatelessWidget {
  const TallyUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TallyUp',
      debugShowCheckedModeBanner: false,
      theme: TallyTheme.lightTheme,
      // We start with a Placeholder for the Dashboard
      home: const DashboardScreen(), 
    );
  }
}