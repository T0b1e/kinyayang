import 'package:flutter/material.dart';
import 'package:kinyayang/app/navigation/main_scaffold.dart';
import 'package:kinyayang/app/theme/app_theme.dart';

class KinyayangApp extends StatelessWidget {
  const KinyayangApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kinyayang',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: const MainScaffold(),
    );
  }
}
