import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import 'package:mubassat_law/config/api_config.dart';
import 'package:mubassat_law/models/chat_message.dart';

enum ChatStatus { ready, submitted, streaming, error }

class ChatProvider extends ChangeNotifier {
  final List<ChatMessage> _messages = [];
  final List<ChatSession> _history = [];
  ChatStatus _status = ChatStatus.ready;
  String _currentChatId = const Uuid().v4();
  String _selectedModel = ApiConfig.defaultModel;
  String _streamingContent = '';
  String? _error;
  http.Client? _activeClient;
  StreamSubscription<String>? _activeSubscription;

  // ─── Getters ──────────────────────────────────────────────────
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  List<ChatSession> get history => List.unmodifiable(_history);
  ChatStatus get status => _status;
  String get currentChatId => _currentChatId;
  String get selectedModel => _selectedModel;
  String? get error => _error;
  bool get isStreaming =>
      _status == ChatStatus.streaming || _status == ChatStatus.submitted;
  bool get hasMessages => _messages.isNotEmpty;
  int get messageCount => _messages.length;

  // ─── Model Selection ─────────────────────────────────────────
  void setModel(String modelId) {
    if (_selectedModel != modelId) {
      _selectedModel = modelId;
      notifyListeners();
    }
  }

  Map<String, dynamic> get currentModelInfo {
    return ApiConfig.models.firstWhere(
      (m) => m['id'] == _selectedModel,
      orElse: () => ApiConfig.models.first,
    );
  }

  // ─── Chat Management ─────────────────────────────────────────
  void startNewChat() {
    stopStreaming();
    _messages.clear();
    _currentChatId = const Uuid().v4();
    _status = ChatStatus.ready;
    _error = null;
    _streamingContent = '';
    notifyListeners();
  }

  void loadChat(String chatId) {
    if (chatId == _currentChatId) return;
    stopStreaming();
    _messages.clear();
    _currentChatId = chatId;
    _status = ChatStatus.ready;
    _error = null;
    notifyListeners();
    _fetchChatMessages(chatId);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ─── Send Message ─────────────────────────────────────────────
  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    if (_status == ChatStatus.submitted || _status == ChatStatus.streaming) {
      return;
    }

    // Add user message
    final userMsg = ChatMessage.create(
      id: const Uuid().v4(),
      role: 'user',
      content: trimmed,
    );
    _messages.add(userMsg);
    _status = ChatStatus.submitted;
    _error = null;
    _streamingContent = '';
    notifyListeners();

    // Add placeholder assistant message
    final assistantId = const Uuid().v4();
    _messages.add(ChatMessage.create(
      id: assistantId,
      role: 'assistant',
      content: '',
    ));
    notifyListeners();

    try {
      _activeClient = http.Client();
      final request = http.Request('POST', Uri.parse(ApiConfig.chatEndpoint));
      request.headers['Content-Type'] = 'application/json';

      request.body = jsonEncode({
        'id': _currentChatId,
        'message': {
          'id': userMsg.id,
          'role': 'user',
          'parts': [
            {'type': 'text', 'text': trimmed}
          ],
        },
        'selectedChatModel': _selectedModel,
        'selectedVisibilityType': 'private',
      });

      final response = await _activeClient!.send(request);

      if (response.statusCode != 200) {
        throw Exception('Server error: ${response.statusCode}');
      }

      _status = ChatStatus.streaming;
      notifyListeners();

      final completer = Completer<void>();

      _activeSubscription = response.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen(
        (line) {
          if (line.startsWith('0:')) {
            final textData = line.substring(2);
            try {
              final decoded = jsonDecode(textData);
              if (decoded is String) {
                _streamingContent += decoded;
              }
            } catch (_) {
              _streamingContent += textData;
            }

            // Update assistant message
            final idx = _messages.lastIndexWhere((m) => m.role == 'assistant');
            if (idx >= 0) {
              _messages[idx] = ChatMessage.create(
                id: assistantId,
                role: 'assistant',
                content: _streamingContent,
              );
              notifyListeners();
            }
          }
        },
        onDone: () {
          _status = ChatStatus.ready;
          _activeClient = null;
          _activeSubscription = null;
          notifyListeners();
          fetchHistory();
          if (!completer.isCompleted) completer.complete();
        },
        onError: (e) {
          _handleStreamError(assistantId, e.toString());
          if (!completer.isCompleted) completer.complete();
        },
        cancelOnError: true,
      );

      await completer.future;
    } catch (e) {
      _handleStreamError(assistantId, e.toString());
    }
  }

  void _handleStreamError(String assistantId, String errorMsg) {
    _status = ChatStatus.error;
    _activeClient = null;
    _activeSubscription = null;

    if (errorMsg.contains('insufficient_quota')) {
      _error = 'انتهى رصيد المفتاح — يرجى تحديث المفتاح';
    } else if (errorMsg.contains('SocketException') ||
        errorMsg.contains('Connection')) {
      _error = 'تعذر الاتصال بالخادم — تأكد من تشغيل السيرفر';
    } else {
      _error = 'حدث خطأ — يرجى المحاولة مرة أخرى';
    }

    // Update assistant message if empty
    final idx = _messages.lastIndexWhere((m) => m.role == 'assistant');
    if (idx >= 0 && _messages[idx].isEmpty) {
      _messages[idx] = ChatMessage.create(
        id: assistantId,
        role: 'assistant',
        content: '⚠️ $_error',
      );
    }
    notifyListeners();
  }

  // ─── Stop Streaming ───────────────────────────────────────────
  void stopStreaming() {
    _activeSubscription?.cancel();
    _activeClient?.close();
    _activeSubscription = null;
    _activeClient = null;

    if (_status == ChatStatus.streaming || _status == ChatStatus.submitted) {
      _status = ChatStatus.ready;
      notifyListeners();
    }
  }

  // ─── Retry Last ───────────────────────────────────────────────
  void retryLast() {
    if (_messages.length < 2) return;

    // Remove failed assistant message
    final lastAssistant = _messages.lastIndexWhere((m) => m.isAssistant);
    if (lastAssistant >= 0) {
      _messages.removeAt(lastAssistant);
    }

    // Get last user message
    final lastUser = _messages.lastWhere(
      (m) => m.isUser,
      orElse: () => _messages.last,
    );

    _messages.removeLast();
    _status = ChatStatus.ready;
    _error = null;
    notifyListeners();

    sendMessage(lastUser.content);
  }

  // ─── History ──────────────────────────────────────────────────
  Future<void> fetchHistory() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.historyEndpoint}?limit=30'),
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _history.clear();
        _history.addAll(data.map((e) => ChatSession.fromJson(e)));
        notifyListeners();
      }
    } catch (_) {
      // Silent fail — history is non-critical
    }
  }

  Future<void> _fetchChatMessages(String chatId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.historyEndpoint}/$chatId'),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['messages'] is List) {
          _messages.clear();
          for (final msg in data['messages']) {
            _messages.add(ChatMessage.fromJson(msg));
          }
          notifyListeners();
        }
      }
    } catch (_) {}
  }

  // ─── Delete Chat ──────────────────────────────────────────────
  Future<void> deleteChat(String chatId) async {
    try {
      await http.delete(
        Uri.parse('${ApiConfig.historyEndpoint}/$chatId'),
      );
      _history.removeWhere((s) => s.id == chatId);
      if (chatId == _currentChatId) {
        startNewChat();
      }
      notifyListeners();
    } catch (_) {}
  }

  @override
  void dispose() {
    stopStreaming();
    super.dispose();
  }
}
