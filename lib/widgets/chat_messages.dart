import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mubassat_law/config/constants.dart';
import 'package:mubassat_law/providers/chat_provider.dart';
import 'package:mubassat_law/widgets/message_bubble.dart';

class ChatMessages extends StatefulWidget {
  const ChatMessages({super.key});

  @override
  State<ChatMessages> createState() => _ChatMessagesState();
}

class _ChatMessagesState extends State<ChatMessages> {
  final ScrollController _scrollCtrl = ScrollController();
  bool _isAutoScrolling = true;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final atBottom = _scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 80;
    if (_isAutoScrolling != atBottom) {
      setState(() => _isAutoScrolling = atBottom);
    }
  }

  void _scrollToBottom({bool animate = true}) {
    if (!_scrollCtrl.hasClients) return;
    if (animate) {
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    } else {
      _scrollCtrl.jumpTo(_scrollCtrl.position.maxScrollExtent);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, chat, _) {
        // Auto-scroll when streaming
        if (_isAutoScrolling && chat.isStreaming) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollToBottom(animate: false);
          });
        }

        // Scroll to bottom on new user message
        if (chat.messages.isNotEmpty && chat.messages.last.isUser) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollToBottom();
          });
        }

        return Stack(
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.maxChatWidth,
                ),
                child: ListView.builder(
                  controller: _scrollCtrl,
                  padding:
                      const EdgeInsets.symmetric(vertical: 16),
                  itemCount: chat.messages.length,
                  itemBuilder: (_, index) {
                    final msg = chat.messages[index];
                    final isLast = index == chat.messages.length - 1;
                    return MessageBubble(
                      key: ValueKey(msg.id),
                      message: msg,
                      isStreaming: isLast && chat.isStreaming,
                    );
                  },
                ),
              ),
            ),

            // Scroll-to-bottom FAB
            if (!_isAutoScrolling)
              Positioned(
                bottom: 12,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: () {
                      _isAutoScrolling = true;
                      _scrollToBottom();
                    },
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Colors.white.withOpacity(0.5),
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
