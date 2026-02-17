import 'dart:math';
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
  late AnimationController _ctrl;
  late Animation<double> _slideAnim, _fadeAnim;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    )..forward();

    _slideAnim = Tween(begin: 14.0, end: 0.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );
    _fadeAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _copyToClipboard() {
    Clipboard.setData(ClipboardData(text: widget.message.content));
    setState(() => _copied = true);
    HapticFeedback.lightImpact();
    Future.delayed(const Duration(seconds: 2),
        () => mounted ? setState(() => _copied = false) : null);
  }

  @override
  Widget build(BuildContext context) {
    final isUser = widget.message.isUser;

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) => Opacity(
        opacity: _fadeAnim.value,
        child: Transform.translate(
          offset: Offset(0, _slideAnim.value),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Align(
              alignment: isUser
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: isUser ? _buildUserBubble() : _buildAssistantBubble(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUserBubble() {
    return ConstrainedBox(
      constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: const BorderRadiusDirectional.only(
            topStart: Radius.circular(20),
            topEnd: Radius.circular(20),
            bottomStart: Radius.circular(20),
            bottomEnd: Radius.circular(6),
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryGreen.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          widget.message.content,
          style: GoogleFonts.tajawal(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.white,
            height: 1.6,
          ),
        ),
      ),
    );
  }

  Widget _buildAssistantBubble() {
    final isLoading =
        widget.isStreaming && widget.message.isEmpty;

    return ConstrainedBox(
      constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.88),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // AI avatar
          Container(
            width: 32,
            height: 32,
            margin: const EdgeInsetsDirectional.only(end: 10, top: 2),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.balance_rounded,
              color: Colors.white,
              size: 15,
            ),
          ),

          // Content
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.cardDark,
                    borderRadius: const BorderRadiusDirectional.only(
                      topStart: Radius.circular(6),
                      topEnd: Radius.circular(20),
                      bottomStart: Radius.circular(20),
                      bottomEnd: Radius.circular(20),
                    ),
                    border: Border.all(
                      color: AppTheme.borderSubtleDark,
                    ),
                  ),
                  child: isLoading
                      ? _buildTypingIndicator()
                      : _buildMarkdownContent(),
                ),

                // Actions (only for completed messages with content)
                if (!isLoading && widget.message.isNotEmpty)
                  _buildActions(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMarkdownContent() {
    return MarkdownBody(
      data: widget.message.content,
      selectable: true,
      styleSheet: MarkdownStyleSheet(
        p: GoogleFonts.tajawal(
          fontSize: 14,
          height: 1.7,
          color: Colors.white.withOpacity(0.88),
        ),
        h1: GoogleFonts.tajawal(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          height: 1.4,
        ),
        h2: GoogleFonts.tajawal(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          height: 1.4,
        ),
        h3: GoogleFonts.tajawal(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.white.withOpacity(0.9),
          height: 1.4,
        ),
        strong: GoogleFonts.tajawal(
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        em: GoogleFonts.tajawal(
          fontStyle: FontStyle.italic,
          color: Colors.white.withOpacity(0.8),
        ),
        code: GoogleFonts.sourceCodePro(
          fontSize: 13,
          color: AppTheme.primaryGreen,
          backgroundColor: AppTheme.surface2Dark.withOpacity(0.6),
        ),
        codeblockDecoration: BoxDecoration(
          color: AppTheme.surface2Dark,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.borderSubtleDark),
        ),
        codeblockPadding: const EdgeInsets.all(14),
        blockquoteDecoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(
              color: AppTheme.primaryGreen.withOpacity(0.4),
              width: 3,
            ),
          ),
        ),
        blockquotePadding:
            const EdgeInsets.only(left: 14, top: 4, bottom: 4),
        listBullet: GoogleFonts.tajawal(
          fontSize: 14,
          color: AppTheme.primaryGreen.withOpacity(0.7),
        ),
        listBulletPadding: const EdgeInsets.only(right: 8),
        horizontalRuleDecoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: AppTheme.borderDark.withOpacity(0.5),
            ),
          ),
        ),
        tableBorder: TableBorder.all(
          color: AppTheme.borderDark.withOpacity(0.5),
          borderRadius: BorderRadius.circular(8),
        ),
        tableHead: GoogleFonts.tajawal(
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        tableBody: GoogleFonts.tajawal(
          color: Colors.white.withOpacity(0.8),
        ),
        tableCellsPadding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return SizedBox(
      height: 24,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: 600 + i * 200),
            builder: (_, value, __) {
              return Container(
                width: 7,
                height: 7,
                margin: const EdgeInsets.symmetric(horizontal: 2.5),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen
                      .withOpacity(0.3 + 0.4 * sin(value * pi * 2)),
                  shape: BoxShape.circle,
                ),
              );
            },
          );
        }),
      ),
    );
  }

  Widget _buildActions() {
    return Padding(
      padding: const EdgeInsets.only(top: 6, right: 4, left: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ActionButton(
            icon: _copied
                ? Icons.check_rounded
                : Icons.content_copy_rounded,
            label: _copied ? 'تم النسخ' : 'نسخ',
            color: _copied ? AppTheme.primaryGreen : null,
            onTap: _copyToClipboard,
          ),
        ],
      ),
    );
  }
}

// ─── Small Action Button ────────────────────────────────────────
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? Colors.white.withOpacity(0.3);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: c),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.tajawal(
                fontSize: 11,
                color: c,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
