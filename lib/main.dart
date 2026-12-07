
import 'package:flutter/material.dart';

// استيراد إعدادات التصميم
import 'core/theme/app_theme.dart';

// استيراد أسماء الصفحات
import 'core/routes/app_routes.dart';

// استيراد الشاشات
import 'features/splash/presentation/splash_screen.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/presentation/register_screen.dart';
import 'features/dashboard/presentation/dashboard_screen.dart';

void main() {
  runApp(const FinanceApp());
}

class FinanceApp extends StatelessWidget {
  const FinanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'Smart Finance',

      // تطبيق التصميم الداكن
      theme: AppTheme.darkTheme,

      // أول صفحة تظهر عند تشغيل التطبيق
      initialRoute: AppRoutes.splash,

      // ربط جميع الصفحات بمساراتها
      routes: {
        AppRoutes.splash: (context) => const SplashScreen(),
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.register: (context) => const RegisterScreen(),
        AppRoutes.dashboard: (context) => const DashboardScreen(),
      },
    );
  }
}
