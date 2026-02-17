/// App-wide constants matching Next.js مبسط LAW design system
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'مبسط LAW';
  static const String appNameAr = 'مبسط';
  static const String appNameEn = 'LAW';
  static const String appTagline = 'مستشارك القانوني الذكي';
  static const String appDescription =
      'مساعدك القانوني الذكي المتخصص في الأنظمة السعودية';
  static const String appVersion = '1.0.0';

  // Durations
  static const Duration splashDuration = Duration(milliseconds: 3000);
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animNormal = Duration(milliseconds: 350);
  static const Duration animSlow = Duration(milliseconds: 600);
  static const Duration animVerySlow = Duration(milliseconds: 1200);

  // Layout
  static const double maxChatWidth = 800.0;
  static const double maxGreetingWidth = 640.0;
  static const double inputMaxHeight = 150.0;
  static const double drawerWidth = 300.0;
  static const double avatarSize = 38.0;
  static const double bubbleRadius = 22.0;

  // Quick Actions (matching Next.js greeting QUICK_ACTIONS exactly)
  static const List<Map<String, dynamic>> quickActions = [
    {
      'icon': 'scale',
      'label': 'استشارة قانونية',
      'description': 'توجيهات متخصصة في الأنظمة السعودية',
      'color': 0xFF10B981,
    },
    {
      'icon': 'file_text',
      'label': 'مراجعة عقد',
      'description': 'تحليل بنود العقود وتقييم المخاطر',
      'color': 0xFF3B82F6,
    },
    {
      'icon': 'briefcase',
      'label': 'قضايا عمالية',
      'description': 'حقوق العمال والتعويضات',
      'color': 0xFF8B5CF6,
    },
    {
      'icon': 'book',
      'label': 'الأنظمة واللوائح',
      'description': 'البحث في أنظمة المملكة',
      'color': 0xFFF59E0B,
    },
  ];

  // Feature chips (matching Next.js FEATURES)
  static const List<Map<String, dynamic>> features = [
    {'icon': 'shield', 'text': 'مصادر رسمية'},
    {'icon': 'gavel', 'text': 'أنظمة سعودية'},
    {'icon': 'sparkles', 'text': 'ذكاء اصطناعي'},
  ];

  // Suggested Questions
  static const List<Map<String, String>> suggestedQuestions = [
    {
      'title': 'حقوق الموظف',
      'body': 'ما هي حقوق الموظف في نظام العمل السعودي؟',
      'icon': 'work',
    },
    {
      'title': 'عقد الإيجار',
      'body': 'كيف أكتب عقد إيجار صحيح قانونياً في السعودية؟',
      'icon': 'house',
    },
    {
      'title': 'تأسيس شركة',
      'body': 'ما هي إجراءات تأسيس شركة ذات مسؤولية محدودة؟',
      'icon': 'business_center',
    },
    {
      'title': 'مكافأة نهاية الخدمة',
      'body': 'كيف تُحسب مكافأة نهاية الخدمة في القطاع الخاص؟',
      'icon': 'payments',
    },
    {
      'title': 'الفصل التعسفي',
      'body': 'ما هي حقوقي في حالة الفصل التعسفي من العمل؟',
      'icon': 'warning',
    },
    {
      'title': 'الحضانة',
      'body': 'ما هي شروط الحضانة في النظام السعودي؟',
      'icon': 'child_care',
    },
  ];

  // Disclaimer
  static const String disclaimer =
      'المعلومات للاسترشاد فقط ولا تُعد استشارة ملزمة. يُنصح بالتواصل مع محامٍ مرخص.';
}
