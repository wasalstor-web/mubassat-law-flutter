class ChatMessage {
  final String id;
  final String role;
  final String content;
  final DateTime createdAt;
  final Map<String, dynamic>? metadata;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
    this.metadata,
  });

  factory ChatMessage.create({
    required String id,
    required String role,
    required String content,
  }) {
    return ChatMessage(
      id: id,
      role: role,
      content: content,
      createdAt: DateTime.now(),
    );
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    String content = '';
    if (json['parts'] != null && json['parts'] is List) {
      for (final part in json['parts']) {
        if (part is Map && part['type'] == 'text') {
          content += part['text'] ?? '';
        }
      }
    } else {
      content = json['content']?.toString() ?? '';
    }

    return ChatMessage(
      id: json['id']?.toString() ?? '',
      role: json['role']?.toString() ?? 'user',
      content: content,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      metadata: json['metadata'] is Map<String, dynamic>
          ? json['metadata']
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role,
        'parts': [
          {'type': 'text', 'text': content}
        ],
      };

  ChatMessage copyWith({String? content, Map<String, dynamic>? metadata}) {
    return ChatMessage(
      id: id,
      role: role,
      content: content ?? this.content,
      createdAt: createdAt,
      metadata: metadata ?? this.metadata,
    );
  }

  bool get isUser => role == 'user';
  bool get isAssistant => role == 'assistant';
  bool get isEmpty => content.trim().isEmpty;
  bool get isNotEmpty => content.trim().isNotEmpty;

  /// Estimate word count for reading time
  int get wordCount => content.split(RegExp(r'\s+')).length;

  /// Estimated reading time in seconds
  int get readingTimeSec => (wordCount / 3.5).ceil(); // Arabic ~3.5 WPS
}

class ChatSession {
  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int? messageCount;

  const ChatSession({
    required this.id,
    required this.title,
    required this.createdAt,
    this.updatedAt,
    this.messageCount,
  });

  factory ChatSession.fromJson(Map<String, dynamic> json) {
    return ChatSession(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'محادثة جديدة',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
      messageCount: json['messageCount'] is int ? json['messageCount'] : null,
    );
  }

  /// Relative time string (e.g., "قبل 5 دقائق")
  String get relativeTime {
    final diff = DateTime.now().difference(updatedAt ?? createdAt);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'قبل ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'قبل ${diff.inHours} ساعة';
    if (diff.inDays < 7) return 'قبل ${diff.inDays} يوم';
    if (diff.inDays < 30) return 'قبل ${(diff.inDays / 7).floor()} أسبوع';
    return 'قبل ${(diff.inDays / 30).floor()} شهر';
  }
}
