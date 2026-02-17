class ApiConfig {
  ApiConfig._();

  /// Base URL — change to your deployed Next.js backend
  static const String baseUrl = 'http://localhost:3000';

  // API endpoints
  static const String chatEndpoint = '$baseUrl/api/chat';
  static const String historyEndpoint = '$baseUrl/api/history';
  static const String authEndpoint = '$baseUrl/api/auth/session';
  static const String voteEndpoint = '$baseUrl/api/vote';

  // Default model
  static const String defaultModel = 'openai/gpt-5.2';

  // Available models with rich metadata
  static const List<Map<String, dynamic>> models = [
    {
      'id': 'openai/gpt-5.2',
      'name': 'GPT-5.2',
      'nameAr': 'الأحدث والأقوى',
      'provider': 'OpenAI',
      'providerAr': 'أوبن إيه آي',
      'description': 'أحدث وأقوى نموذج — دقة عالية في التحليل القانوني',
      'tier': 'premium',
      'icon': 'auto_awesome',
    },
    {
      'id': 'openai/gpt-4o',
      'name': 'GPT-4o',
      'nameAr': 'المتقدم',
      'provider': 'OpenAI',
      'providerAr': 'أوبن إيه آي',
      'description': 'نموذج متعدد القدرات مع فهم عميق للسياق',
      'tier': 'advanced',
      'icon': 'psychology',
    },
    {
      'id': 'openai/gpt-4o-mini',
      'name': 'GPT-4o Mini',
      'nameAr': 'السريع',
      'provider': 'OpenAI',
      'providerAr': 'أوبن إيه آي',
      'description': 'سريع واقتصادي — مثالي للأسئلة البسيطة',
      'tier': 'standard',
      'icon': 'bolt',
    },
    {
      'id': 'anthropic/claude-sonnet-4.5',
      'name': 'Claude Sonnet',
      'nameAr': 'الذكي',
      'provider': 'Anthropic',
      'providerAr': 'أنثروبيك',
      'description': 'تحليل دقيق وشامل — الأفضل للمواضيع المعقدة',
      'tier': 'advanced',
      'icon': 'stars',
    },
    {
      'id': 'anthropic/claude-haiku-4.5',
      'name': 'Claude Haiku',
      'nameAr': 'الخفيف',
      'provider': 'Anthropic',
      'providerAr': 'أنثروبيك',
      'description': 'ردود فورية — مثالي للاستفسارات السريعة',
      'tier': 'standard',
      'icon': 'speed',
    },
  ];
}
