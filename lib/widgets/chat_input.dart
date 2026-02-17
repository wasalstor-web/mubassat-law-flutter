import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:mubassat_law/config/theme.dart';
import 'package:mubassat_law/config/constants.dart';
import 'package:mubassat_law/providers/chat_provider.dart';
import 'package:mubassat_law/widgets/model_selector.dart';

class ChatInput extends StatefulWidget {
  const ChatInput({super.key});

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput>
    with SingleTickerProviderStateMixin {
  final TextEditingController _textCtrl = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _hasText = false;
  late AnimationController _sendCtrl;
  late Animation<double> _sendScale;

  @override
  void initState() {
    super.initState();
    _textCtrl.addListener(() {
      final has = _textCtrl.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
    _sendCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _sendScale = Tween(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _sendCtrl, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    _focusNode.dispose();
    _sendCtrl.dispose();
    super.dispose();
  }

  void _send() {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) return;
    final chat = context.read<ChatProvider>();
    if (chat.isStreaming) return;
    chat.sendMessage(text);
    _textCtrl.clear();
    _focusNode.requestFocus();
    HapticFeedback.mediumImpact();
  }

  @override
  void didUpdateWidget(covariant ChatInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_hasText) {
      _sendCtrl.forward();
    } else {
      _sendCtrl.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, chat, _) {
        // Animate send button
        if (_hasText && !chat.isStreaming) {
          _sendCtrl.forward();
        } else {
          _sendCtrl.reverse();
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Error banner
            if (chat.error != null) _buildErrorBanner(chat),

            // Input area with glass effect
            ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceDark.withOpacity(0.8),
                    border: Border(
                      top: BorderSide(
                        color: AppTheme.borderDark.withOpacity(0.4),
                      ),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      children: [
                        _buildModelRow(chat),
                        _buildInputRow(chat),
                        const SizedBox(height: 4),
                      ],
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

  Widget _buildErrorBanner(ChatProvider chat) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppTheme.error.withOpacity(0.1),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded,
              size: 16, color: AppTheme.error.withOpacity(0.8)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              chat.error!,
              style: GoogleFonts.tajawal(
                fontSize: 12,
                color: AppTheme.error.withOpacity(0.9),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => chat.retryLast(),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppTheme.error.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'إعادة',
                style: GoogleFonts.tajawal(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.error,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: () => chat.clearError(),
            child: Icon(Icons.close_rounded,
                size: 16, color: AppTheme.error.withOpacity(0.5)),
          ),
        ],
      ),
    );
  }

  Widget _buildModelRow(ChatProvider chat) {
    final model = chat.currentModelInfo;
    return GestureDetector(
      onTap: () => _showModelSelector(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryGreen.withOpacity(0.3),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              model['name'] as String,
              style: GoogleFonts.tajawal(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.white.withOpacity(0.4),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: Colors.white.withOpacity(0.3),
            ),
          ],
        ),
      ),
    );
  }

  void _showModelSelector() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ModelSelector(),
    );
  }

  Widget _buildInputRow(ChatProvider chat) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.maxChatWidth,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Text field
              Expanded(
                child: Container(
                  constraints: const BoxConstraints(
                    maxHeight: AppConstants.inputMaxHeight,
                  ),
                  decoration: AppTheme.glassDecoration(
                    borderRadius: 20,
                    borderColor: _focusNode.hasFocus
                        ? AppTheme.primaryGreen.withOpacity(0.3)
                        : Colors.white.withOpacity(0.06),
                  ),
                  child: TextField(
                    controller: _textCtrl,
                    focusNode: _focusNode,
                    maxLines: 5,
                    minLines: 1,
                    textDirection: TextDirection.rtl,
                    style: GoogleFonts.tajawal(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                      height: 1.5,
                    ),
                    decoration: InputDecoration(
                      hintText: 'اكتب سؤالك القانوني...',
                      hintStyle: GoogleFonts.tajawal(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.2),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                    ),
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // Send / Stop button
              AnimatedBuilder(
                animation: _sendCtrl,
                builder: (context, _) {
                  if (chat.isStreaming) {
                    return _buildStopButton(chat);
                  }
                  return Transform.scale(
                    scale: _hasText ? _sendScale.value : 0.8,
                    child: _buildSendButton(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSendButton() {
    return GestureDetector(
      onTap: _hasText ? _send : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          gradient: _hasText ? AppTheme.primaryGradient : null,
          color: _hasText ? null : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(14),
          boxShadow: _hasText
              ? [
                  BoxShadow(
                    color: AppTheme.primaryGreen.withOpacity(0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Icon(
          Icons.arrow_upward_rounded,
          color: _hasText
              ? Colors.white
              : Colors.white.withOpacity(0.2),
          size: 20,
        ),
      ),
    );
  }

  Widget _buildStopButton(ChatProvider chat) {
    return GestureDetector(
      onTap: () {
        chat.stopStreaming();
        HapticFeedback.mediumImpact();
      },
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppTheme.error.withOpacity(0.15),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppTheme.error.withOpacity(0.3),
          ),
        ),
        child: Icon(
          Icons.stop_rounded,
          color: AppTheme.error.withOpacity(0.8),
          size: 20,
        ),
      ),
    );
  }
}
