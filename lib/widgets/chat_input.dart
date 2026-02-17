import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:mubassat_law/config/theme.dart';
import 'package:mubassat_law/providers/chat_provider.dart';
import 'package:mubassat_law/widgets/model_selector.dart';

class ChatInput extends StatefulWidget {
  const ChatInput({super.key});

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput>
    with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _hasText = false;
  bool _isFocused = false;
  late AnimationController _sendBtnController;
  late Animation<double> _sendScale;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
    _focusNode.addListener(_onFocusChanged);

    _sendBtnController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _sendScale = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _sendBtnController, curve: Curves.easeOutBack),
    );
  }

  void _onTextChanged() {
    final hasText = _controller.text.trim().isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
      if (hasText) {
        _sendBtnController.forward();
      } else {
        _sendBtnController.reverse();
      }
    }
  }

  void _onFocusChanged() {
    setState(() => _isFocused = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _sendBtnController.dispose();
    super.dispose();
  }

  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final chat = context.read<ChatProvider>();
    if (chat.isStreaming) return;

    HapticFeedback.mediumImpact();
    chat.sendMessage(text);
    _controller.clear();
    _focusNode.requestFocus();
  }

  void _handleStop() {
    HapticFeedback.lightImpact();
    context.read<ChatProvider>().stopStreaming();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, chat, _) {
        final isLoading = chat.isStreaming;

        return ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.surfaceDark.withOpacity(0.9),
                border: Border(
                  top: BorderSide(
                    color: _isFocused
                        ? AppTheme.primaryGreen.withOpacity(0.2)
                        : AppTheme.borderDark.withOpacity(0.4),
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Error banner
                    if (chat.error != null) _buildErrorBanner(chat),

                    // Top row: model selector
                    Padding(
                      padding:
                          const EdgeInsets.only(top: 8, left: 16, right: 16),
                      child: Row(
                        children: [
                          const ModelSelector(),
                          const Spacer(),
                          if (isLoading)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 10,
                                  height: 10,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.5,
                                    color: AppTheme.primaryGreen
                                        .withOpacity(0.5),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'يكتب...',
                                  style: GoogleFonts.tajawal(
                                    fontSize: 12,
                                    color:
                                        AppTheme.primaryGreen.withOpacity(0.5),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),

                    // Input row
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // Send / Stop button
                          AnimatedBuilder(
                            animation: _sendScale,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _hasText || isLoading
                                    ? _sendScale.value
                                    : 0.85,
                                child: child,
                              );
                            },
                            child: isLoading
                                ? _buildStopButton()
                                : _buildSendButton(),
                          ),
                          const SizedBox(width: 8),
                          // Text Field
                          Expanded(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              constraints:
                                  const BoxConstraints(maxHeight: 150),
                              decoration: BoxDecoration(
                                color: AppTheme.surface2Dark,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: _isFocused
                                      ? AppTheme.primaryGreen.withOpacity(0.3)
                                      : AppTheme.borderDark,
                                  width: _isFocused ? 1.5 : 1,
                                ),
                                boxShadow: _isFocused
                                    ? [
                                        BoxShadow(
                                          color: AppTheme.primaryGreen
                                              .withOpacity(0.05),
                                          blurRadius: 12,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: TextField(
                                controller: _controller,
                                focusNode: _focusNode,
                                textDirection: TextDirection.rtl,
                                textAlign: TextAlign.right,
                                maxLines: 5,
                                minLines: 1,
                                enabled: !isLoading,
                                style: GoogleFonts.tajawal(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 15,
                                  height: 1.5,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'اكتب استفسارك القانوني...',
                                  hintStyle: GoogleFonts.tajawal(
                                    color: Colors.white.withOpacity(0.2),
                                    fontSize: 15,
                                  ),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 12,
                                  ),
                                ),
                                onSubmitted: (_) => _handleSend(),
                                textInputAction: TextInputAction.send,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorBanner(ChatProvider chat) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: AppTheme.error.withOpacity(0.08),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 16,
            color: AppTheme.error.withOpacity(0.7),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              chat.error!,
              style: GoogleFonts.tajawal(
                fontSize: 12,
                color: AppTheme.error.withOpacity(0.8),
              ),
              textDirection: TextDirection.rtl,
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              chat.clearError();
              chat.retryLast();
            },
            child: Text(
              'إعادة المحاولة',
              style: GoogleFonts.tajawal(
                fontSize: 12,
                color: AppTheme.error,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSendButton() {
    return Material(
      color: _hasText ? AppTheme.primaryGreen : AppTheme.surface2Dark,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: _hasText ? _handleSend : null,
        borderRadius: BorderRadius.circular(22),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: _hasText
                ? null
                : Border.all(color: AppTheme.borderDark),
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
            color:
                _hasText ? Colors.white : Colors.white.withOpacity(0.2),
            size: 22,
          ),
        ),
      ),
    );
  }

  Widget _buildStopButton() {
    return Material(
      color: AppTheme.error.withOpacity(0.15),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: _handleStop,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: AppTheme.error.withOpacity(0.3),
            ),
          ),
          child: Icon(
            Icons.stop_rounded,
            color: AppTheme.error.withOpacity(0.8),
            size: 22,
          ),
        ),
      ),
    );
  }
}
