/// App-wide constants for مبسط LAW
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'مبسط LAW';
  static const String appNameAr = 'مبسط';
  static const String appNameEn = 'LAW';
  static const String appTagline = 'مستشارك القانوني الذكي';
  static const String appDescription = 'مساعدك الذكي للاستشارات القانونية السعودية';
  static const String appVersion = '1.0.0';

  // Durations
  static const Duration splashDuration = Duration(milliseconds: 2800);
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animNormal = Duration(milliseconds: 350);
  static const Duration animSlow = Duration(milliseconds: 600);
  static const Duration animVerySlow = Duration(milliseconds: 1200);

  // Layout
  static const double maxChatWidth = 800.0;
  static const double inputMaxHeight = 150.0;
  static const double drawerWidth = 300.0;
  static const double avatarSize = 38.0;
  static const double bubbleRadius = 22.0;

  // Legal Specializations
  static const List<Map<String, dynamic>> specializations = [
    {'icon': 'gavel', 'label': 'نظام العمل', 'color': 0xFF16A34A},
    {'icon': 'business', 'label': 'النظام التجاري', 'color': 0xFF2563EB},
    {'icon': 'family', 'label': 'الأحوال الشخصية', 'color': 0xFFD97706},
    {'icon': 'account_balance', 'label': 'نظام المعاملات', 'color': 0xFF7C3AED},
    {'icon': 'security', 'label': 'النظام الجزائي', 'color': 0xFFDC2626},
    {'icon': 'real_estate', 'label': 'النظام العقاري', 'color': 0xFF0891B2},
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
}
