import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:mubassat_law/config/theme.dart';
import 'package:mubassat_law/config/constants.dart';
import 'package:mubassat_law/providers/chat_provider.dart';

class GreetingView extends StatefulWidget {
  const GreetingView({super.key});

  @override
  State<GreetingView> createState() => _GreetingViewState();
}

class _GreetingViewState extends State<GreetingView>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Animation<double> _stagger(double begin, double end) {
    return CurvedAnimation(
      parent: _controller,
      curve: Interval(begin, end, curve: Curves.easeOutCubic),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final isWide = screenW > 600;
    final pad = isWide ? 40.0 : 24.0;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: pad, vertical: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              const SizedBox(height: 32),

              // Hero Section
              _buildFadeSlide(
                animation: _stagger(0.0, 0.35),
                child: _buildHeroSection(),
              ),
              const SizedBox(height: 32),

              // Specialization chips
              _buildFadeSlide(
                animation: _stagger(0.15, 0.5),
                child: _buildSpecializationChips(),
              ),
              const SizedBox(height: 36),

              // Section title
              _buildFadeSlide(
                animation: _stagger(0.3, 0.6),
                child: Row(
                  children: [
                    Container(
                      width: 3,
                      height: 16,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreen,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'ابدأ بسؤال',
                      style: GoogleFonts.tajawal(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Suggestion cards
              ...List.generate(
                AppConstants.suggestedQuestions.length,
                (i) {
                  final delay = 0.35 + (i * 0.08);
                  return _buildFadeSlide(
                    animation: _stagger(delay, min(delay + 0.25, 1.0)),
                    child: _buildSuggestionCard(
                      AppConstants.suggestedQuestions[i],
                      i,
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              // Disclaimer
              _buildFadeSlide(
                animation: _stagger(0.8, 1.0),
                child: _buildDisclaimer(),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFadeSlide({
    required Animation<double> animation,
    required Widget child,
  }) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return Opacity(
          opacity: animation.value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - animation.value)),
            child: child,
          ),
        );
      },
    );
  }

  Widget _buildHeroSection() {
    return Column(
      children: [
        // Logo with ambient glow
        Stack(
          alignment: Alignment.center,
          children: [
            // Outer glow ring
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.primaryGreen.withOpacity(0.12),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            // Logo
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(28),
                boxShadow: AppTheme.glowShadow,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Inner border
                  Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.15),
                        width: 1.5,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.balance_rounded,
                    color: Colors.white,
                    size: 42,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Title with gradient
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: 'مبسط ',
                style: GoogleFonts.tajawal(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.2,
                ),
              ),
              TextSpan(
                text: 'LAW',
                style: GoogleFonts.tajawal(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  foreground: Paint()
                    ..shader = const LinearGradient(
                      colors: [AppTheme.primaryGreen, AppTheme.accent],
                    ).createShader(const Rect.fromLTWH(0, 0, 80, 40)),
                  letterSpacing: 2,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        Text(
          AppConstants.appDescription,
          style: GoogleFonts.tajawal(
            fontSize: 15,
            color: Colors.white.withOpacity(0.4),
            height: 1.6,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildSpecializationChips() {
    final icons = {
      'gavel': Icons.gavel_rounded,
      'business': Icons.business_rounded,
      'family': Icons.family_restroom_rounded,
      'account_balance': Icons.account_balance_rounded,
      'security': Icons.security_rounded,
      'real_estate': Icons.real_estate_agent_rounded,
    };

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: AppConstants.specializations.map((spec) {
        final color = Color(spec['color'] as int);
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.15)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icons[spec['icon']] ?? Icons.circle, size: 14, color: color),
              const SizedBox(width: 6),
              Text(
                spec['label'] as String,
                style: GoogleFonts.tajawal(
                  color: color.withOpacity(0.9),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSuggestionCard(Map<String, String> suggestion, int index) {
    final icons = {
      'work': Icons.work_outline_rounded,
      'house': Icons.home_outlined,
      'business_center': Icons.business_center_outlined,
      'payments': Icons.payments_outlined,
      'warning': Icons.warning_amber_rounded,
      'child_care': Icons.child_care_outlined,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            context
                .read<ChatProvider>()
                .sendMessage(suggestion['body']!);
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppTheme.borderSubtleDark,
              ),
            ),
            child: Row(
              textDirection: TextDirection.rtl,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.primaryGreen.withOpacity(0.12),
                        AppTheme.primaryGreen.withOpacity(0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.primaryGreen.withOpacity(0.1),
                    ),
                  ),
                  child: Icon(
                    icons[suggestion['icon']] ?? Icons.help_outline_rounded,
                    color: AppTheme.primaryGreen,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        suggestion['title']!,
                        style: GoogleFonts.tajawal(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        suggestion['body']!,
                        style: GoogleFonts.tajawal(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 12,
                          height: 1.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.rtl,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppTheme.surface2Dark,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.arrow_back_ios_rounded,
                    color: Colors.white.withOpacity(0.2),
                    size: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDisclaimer() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.warning.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.warning.withOpacity(0.1),
        ),
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: AppTheme.warning.withOpacity(0.5),
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'المعلومات المقدمة لأغراض تعليمية فقط ولا تُعد استشارة قانونية رسمية.',
              style: GoogleFonts.tajawal(
                color: AppTheme.warning.withOpacity(0.5),
                fontSize: 11,
                height: 1.5,
              ),
              textDirection: TextDirection.rtl,
            ),
          ),
        ],
      ),
    );
  }
}
