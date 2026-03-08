import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_theme.dart';
import 'core/providers/app_provider.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/dashboard/dashboard_screen.dart';

class OshudhKhaoApp extends StatelessWidget {
  const OshudhKhaoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        return MaterialApp(
          title: 'OshudhKhao | অষুধ খাও',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: provider.isDarkTheme ? ThemeMode.dark : ThemeMode.light,
          home: provider.isFirstLaunch
              ? const OnboardingScreen()
              : const DashboardScreen(),
        );
      },
    );
  }
}
