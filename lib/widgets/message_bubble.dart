import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mubassat_law/config/theme.dart';
import 'package:mubassat_law/models/chat_message.dart';

class MessageBubble extends StatefulWidget {
  final ChatMessage message;
  final bool isStreaming;

  const MessageBubble({
    super.key,
    required this.message,
    this.isStreaming = false,
  });

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _entryController;
  late Animation<double> _slideUp;
  late Animation<double> _fadeIn;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();

    _slideUp = Tween<double>(begin: 16.0, end: 0.0).animate(
      CurvedAnimation(parent: _entryController, curve: Curves.easeOutCubic),
    );
    _fadeIn = CurvedAnimation(parent: _entryController, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _entryController,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeIn.value,
          child: Transform.translate(
            offset: Offset(0, _slideUp.value),
            child: child,
          ),
        );
      },
      child: widget.message.isUser ? _buildUserBubble() : _buildAssistantBubble(),
    );
  }

  Widget _buildUserBubble() {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: 16, left: 48, right: 16, top: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryGreen, AppTheme.primaryGreenDark],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(22),
                  topRight: Radius.circular(22),
                  bottomLeft: Radius.circular(22),
                  bottomRight: Radius.circular(6),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryGreen.withOpacity(0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                widget.message.content,
                style: GoogleFonts.tajawal(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  height: 1.65,
                ),
                textDirection: TextDirection.rtl,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssistantBubble() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16, right: 16, left: 16, top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AI Avatar with animated ring
          _buildAIAvatar(),
          const SizedBox(width: 10),
          // Message body
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Content card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardDark,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(6),
                      topRight: Radius.circular(22),
                      bottomLeft: Radius.circular(22),
                      bottomRight: Radius.circular(22),
                    ),
                    border: Border.all(
                      color: widget.isStreaming
                          ? AppTheme.primaryGreen.withOpacity(0.2)
                          : AppTheme.borderSubtleDark,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: widget.message.isEmpty && widget.isStreaming
                      ? _buildTypingIndicator()
                      : _buildMarkdownContent(),
                ),
                const SizedBox(height: 6),
                // Action bar
                if (widget.message.isNotEmpty && !widget.isStreaming)
                  _buildActionBar(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIAvatar() {
    return Container(
      width: 36,
      height: 36,
      margin: const EdgeInsets.only(top: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryGreen.withOpacity(0.15),
            AppTheme.accent.withOpacity(0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: widget.isStreaming
              ? AppTheme.primaryGreen.withOpacity(0.4)
              : AppTheme.primaryGreen.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: widget.isStreaming
            ? [
                BoxShadow(
                  color: AppTheme.primaryGreen.withOpacity(0.15),
                  blurRadius: 12,
                ),
              ]
            : null,
      ),
      child: const Icon(
        Icons.auto_awesome_rounded,
        color: AppTheme.primaryGreen,
        size: 17,
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return SizedBox(
      height: 24,
      child: _BouncingDots(),
    );
  }

  Widget _buildMarkdownContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MarkdownBody(
          data: widget.message.content,
          selectable: true,
          styleSheet: _buildMarkdownStyle(),
          softLineBreak: true,
        ),
        if (widget.isStreaming) ...[
          const SizedBox(height: 8),
          _StreamingCursor(),
        ],
      ],
    );
  }

  Widget _buildActionBar() {
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildActionButton(
            icon: _copied ? Icons.check_rounded : Icons.copy_rounded,
            label: _copied ? 'تم النسخ' : 'نسخ',
            onTap: _handleCopy,
            isActive: _copied,
          ),
          const SizedBox(width: 4),
          _buildActionButton(
            icon: Icons.thumb_up_outlined,
            label: 'مفيد',
            onTap: () {},
          ),
          const SizedBox(width: 4),
          _buildActionButton(
            icon: Icons.thumb_down_outlined,
            label: 'غير مفيد',
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: isActive
                    ? AppTheme.primaryGreen
                    : Colors.white.withOpacity(0.25),
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: GoogleFonts.tajawal(
                  fontSize: 11,
                  color: isActive
                      ? AppTheme.primaryGreen
                      : Colors.white.withOpacity(0.25),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleCopy() {
    Clipboard.setData(ClipboardData(text: widget.message.content));
    HapticFeedback.lightImpact();
    setState(() => _copied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  MarkdownStyleSheet _buildMarkdownStyle() {
    final textColor = Colors.white.withOpacity(0.88);
    return MarkdownStyleSheet(
      p: GoogleFonts.tajawal(
        color: textColor,
        fontSize: 15,
        height: 1.75,
      ),
      h1: GoogleFonts.tajawal(
        color: Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.4,
      ),
      h2: GoogleFonts.tajawal(
        color: Colors.white,
        fontSize: 19,
        fontWeight: FontWeight.w700,
        height: 1.4,
      ),
      h3: GoogleFonts.tajawal(
        color: Colors.white,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
      strong: GoogleFonts.tajawal(
        color: Colors.white,
        fontWeight: FontWeight.w700,
      ),
      em: GoogleFonts.tajawal(
        color: Colors.white.withOpacity(0.8),
        fontStyle: FontStyle.italic,
      ),
      listBullet: GoogleFonts.tajawal(
        color: AppTheme.primaryGreen,
        fontSize: 15,
      ),
      listBulletPadding: const EdgeInsets.only(left: 4, right: 8),
      code: GoogleFonts.sourceCodePro(
        color: AppTheme.accent,
        backgroundColor: AppTheme.surface2Dark,
        fontSize: 13,
      ),
      codeblockDecoration: BoxDecoration(
        color: AppTheme.surface1Dark,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderDark),
      ),
      codeblockPadding: const EdgeInsets.all(14),
      blockquoteDecoration: BoxDecoration(
        border: const Border(
          right: BorderSide(color: AppTheme.primaryGreen, width: 3),
        ),
        color: AppTheme.primaryGreen.withOpacity(0.04),
      ),
      blockquotePadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppTheme.borderDark.withOpacity(0.5)),
        ),
      ),
      tableHead: GoogleFonts.tajawal(
        color: Colors.white,
        fontWeight: FontWeight.w600,
        fontSize: 14,
      ),
      tableBody: GoogleFonts.tajawal(
        color: Colors.white.withOpacity(0.8),
        fontSize: 13,
      ),
      tableBorder: TableBorder.all(color: AppTheme.borderDark, width: 1),
      tableCellsPadding: const EdgeInsets.all(8),
    );
  }
}

/// Bouncing dots typing indicator
class _BouncingDots extends StatefulWidget {
  @override
  State<_BouncingDots> createState() => _BouncingDotsState();
}

class _BouncingDotsState extends State<_BouncingDots>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(3, (i) {
      return AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 600),
      );
    });

    _animations = _controllers.map((c) {
      return Tween<double>(begin: 0, end: -6).animate(
        CurvedAnimation(parent: c, curve: Curves.easeInOut),
      );
    }).toList();

    // Stagger the animations
    for (var i = 0; i < 3; i++) {
      Future.delayed(Duration(milliseconds: i * 150), () {
        if (mounted) _controllers[i].repeat(reverse: true);
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return AnimatedBuilder(
          animation: _animations[i],
          builder: (context, child) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              child: Transform.translate(
                offset: Offset(0, _animations[i].value),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen
                        .withOpacity(0.4 + (i * 0.15)),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}

/// Animated streaming cursor
class _StreamingCursor extends StatefulWidget {
  @override
  State<_StreamingCursor> createState() => _StreamingCursorState();
}

class _StreamingCursorState extends State<_StreamingCursor>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: AppTheme.primaryGreen.withOpacity(_controller.value),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryGreen
                    .withOpacity(_controller.value * 0.4),
                blurRadius: 8,
              ),
            ],
          ),
        );
      },
    );
  }
}
