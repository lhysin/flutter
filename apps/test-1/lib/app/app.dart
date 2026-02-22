import 'package:flutter/material.dart';
import 'package:ralph1/app/theme/app_theme.dart';
import 'package:ralph1/features/tasks/presentation/task_home_screen.dart';

class FocusFlowApp extends StatelessWidget {
  const FocusFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FocusFlow',
      theme: AppTheme.light(),
      home: const TaskHomeScreen(),
    );
  }
}
