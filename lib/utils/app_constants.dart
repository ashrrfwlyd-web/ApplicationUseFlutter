// ============================================================
// app_constants.dart
// Centralized constants for the entire application
// ============================================================

import 'package:flutter/material.dart';

class AppColors {
  // Brand palette
  static const Color primary = Color(0xFF1565C0);
  static const Color primaryLight = Color(0xFF1E88E5);
  static const Color primaryDark = Color(0xFF0D47A1);
  static const Color secondary = Color(0xFF00ACC1);
  static const Color accent = Color(0xFF26C6DA);

  // Status colors
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFF57C00);
  static const Color error = Color(0xFFC62828);
  static const Color info = Color(0xFF0277BD);

  // Neutral
  static const Color grey100 = Color(0xFFF5F5F5);
  static const Color grey200 = Color(0xFFEEEEEE);
  static const Color grey400 = Color(0xFFBDBDBD);
  static const Color grey600 = Color(0xFF757575);
  static const Color grey800 = Color(0xFF424242);
}

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

class AppRadius {
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double full = 100.0;
}

class AppStrings {
  // App info
  static const String appName = 'سقيا';
  static const String appTagline = 'توصيل مياه نقية لبابك';
  static const String appVersion = '1.0.0';
  static const String developerName = 'فريق سقيا';
  static const String developerEmail = 'support@siqayah.app';
  static const String supportPhone = '+967-XXX-XXXX';

  // Navigation labels
  static const String home = 'الرئيسية';
  static const String orders = 'الطلبات';
  static const String tracking = 'التتبع';
  static const String profile = 'حسابي';
  static const String notifications = 'الإشعارات';
  static const String settings = 'الإعدادات';
  static const String chat = 'الرسائل';
  static const String history = 'سجل الطلبات';
  static const String help = 'المساعدة';
  static const String about = 'عن التطبيق';
  static const String editProfile = 'تعديل الملف الشخصي';
  static const String adminDashboard = 'لوحة التحكم';

  // Common actions
  static const String save = 'حفظ';
  static const String cancel = 'إلغاء';
  static const String confirm = 'تأكيد';
  static const String retry = 'إعادة المحاولة';
  static const String search = 'بحث';
  static const String filter = 'تصفية';
  static const String logout = 'تسجيل الخروج';
  static const String send = 'إرسال';
  static const String loading = 'جاري التحميل...';
  static const String noData = 'لا توجد بيانات';
  static const String error = 'حدث خطأ';
  static const String success = 'تم بنجاح';
}

class AppAssets {
  // Placeholder paths — add actual assets under flutter.assets in pubspec.yaml
  static const String logo = 'assets/images/logo.png';
  static const String onboarding1 = 'assets/images/onboarding1.png';
  static const String onboarding2 = 'assets/images/onboarding2.png';
  static const String onboarding3 = 'assets/images/onboarding3.png';
}

// Onboarding page data
class OnboardingData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const OnboardingData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  static const List<OnboardingData> pages = [
    OnboardingData(
      title: 'مياه نقية لبابك',
      subtitle: 'نوصل الماء النقي والصحي إلى منزلك في أي وقت تحتاجه',
      icon: Icons.water_drop,
      color: Color(0xFF1565C0),
    ),
    OnboardingData(
      title: 'تتبع طلبك لحظة بلحظة',
      subtitle: 'تابع موقع السائق على الخريطة وتعرف على وقت الوصول بدقة',
      icon: Icons.location_on,
      color: Color(0xFF00ACC1),
    ),
    OnboardingData(
      title: 'طلب سريع وسهل',
      subtitle: 'اطلب بضغطة زر واستمتع بخدمة توصيل فائقة السرعة',
      icon: Icons.flash_on,
      color: Color(0xFF1E88E5),
    ),
  ];
}
