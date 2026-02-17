import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mubassat_law/providers/chat_provider.dart';
import 'package:mubassat_law/widgets/message_bubble.dart';

class ChatMessages extends StatefulWidget {
  const ChatMessages({super.key});

  @override
  State<ChatMessages> createState() => _ChatMessagesState();
}

class _ChatMessagesState extends State<ChatMessages> {
  final ScrollController _scrollController = ScrollController();
  int _lastMessageCount = 0;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool animate = true}) {
    if (!_scrollController.hasClients) return;

    final target = _scrollController.position.maxScrollExtent;
    if (animate) {
      _scrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    } else {
      _scrollController.jumpTo(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, chat, _) {
        // Auto-scroll when new messages arrive or content updates
        if (chat.messages.length != _lastMessageCount ||
            chat.status == ChatStatus.streaming) {
          _lastMessageCount = chat.messages.length;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollToBottom(
              animate: chat.status != ChatStatus.streaming,
            );
          });
        }

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(vertical: 12),
          itemCount: chat.messages.length,
          itemBuilder: (context, index) {
            final message = chat.messages[index];
            final isLastAssistant = message.isAssistant &&
                index == chat.messages.length - 1;
            final isStreaming =
                isLastAssistant && chat.status == ChatStatus.streaming;

            return MessageBubble(
              key: ValueKey(message.id),
              message: message,
              isStreaming: isStreaming,
            );
          },
        );
      },
    );
  }
}
