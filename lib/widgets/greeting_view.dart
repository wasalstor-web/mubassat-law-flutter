import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:mubassat_law/config/theme.dart';
import 'package:mubassat_law/config/constants.dart';
import 'package:mubassat_law/providers/chat_provider.dart';

/// Greeting / empty-state matching Next.js greeting.tsx exactly
class GreetingView extends StatefulWidget {
  const GreetingView({super.key});

  @override
  State<GreetingView> createState() => _GreetingViewState();
}

class _GreetingViewState extends State<GreetingView>
    with TickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _logoAnim, _titleAnim, _descAnim;
  late Animation<double> _chipsAnim, _cardsAnim, _disclaimerAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    _logoAnim = CurvedAnimation(
        parent: _ctrl, curve: const Interval(0.0, 0.3, curve: Curves.easeOut));
    _titleAnim = CurvedAnimation(
        parent: _ctrl, curve: const Interval(0.1, 0.4, curve: Curves.easeOut));
    _descAnim = CurvedAnimation(
        parent: _ctrl, curve: const Interval(0.2, 0.5, curve: Curves.easeOut));
    _chipsAnim = CurvedAnimation(
        parent: _ctrl, curve: const Interval(0.3, 0.6, curve: Curves.easeOut));
    _cardsAnim = CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.4, 0.75, curve: Curves.easeOut));
    _disclaimerAnim = CurvedAnimation(
        parent: _ctrl, curve: const Interval(0.6, 0.9, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _sendQuickAction(String text) {
    context.read<ChatProvider>().sendMessage(text);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final maxWidth = screenWidth > AppConstants.maxGreetingWidth
        ? AppConstants.maxGreetingWidth
        : screenWidth - 32;

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Center(
          child: SizedBox(
            width: maxWidth,
            child: Column(
              children: [
                const SizedBox(height: 32),
                _buildLogo(),
                const SizedBox(height: 24),
                _buildTitle(),
                const SizedBox(height: 8),
                _buildDescription(),
                const SizedBox(height: 16),
                _buildFeatureChips(),
                const SizedBox(height: 32),
                _buildQuickActions(),
                const SizedBox(height: 32),
                _buildDisclaimer(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Opacity(
      opacity: _logoAnim.value,
      child: Transform.scale(
        scale: 0.6 + 0.4 * _logoAnim.value,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Pulsing glow
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryGreen.withOpacity(0.15),
                    blurRadius: 32,
                    spreadRadius: 4,
                  ),
                ],
              ),
            ),
            // Main logo container (matching Next.js rounded-[22px])
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryGreen.withOpacity(0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Inner border
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(19),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.15),
                        width: 1,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.balance_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ],
              ),
            ),
            // Sparkle badge (matching Next.js SparklesIcon badge)
            Positioned(
              bottom: 6,
              right: 6,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF10B981), Color(0xFF059669)],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.surfaceDark,
                    width: 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.emerald500.withOpacity(0.3),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: 10,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Opacity(
      opacity: _titleAnim.value,
      child: Transform.translate(
        offset: Offset(0, 16 * (1 - _titleAnim.value)),
        child: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(children: [
            TextSpan(
              text: AppConstants.appTagline,
              style: GoogleFonts.tajawal(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.3,
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildDescription() {
    return Opacity(
      opacity: _descAnim.value,
      child: Text(
        AppConstants.appDescription,
        textAlign: TextAlign.center,
        style: GoogleFonts.tajawal(
          fontSize: 14,
          color: AppTheme.mutedForeground.withOpacity(0.7),
          fontWeight: FontWeight.w400,
          height: 1.5,
        ),
      ),
    );
  }

  Widget _buildFeatureChips() {
    final iconMap = <String, IconData>{
      'shield': Icons.shield_outlined,
      'gavel': Icons.gavel_rounded,
      'sparkles': Icons.auto_awesome_rounded,
    };

    return Opacity(
      opacity: _chipsAnim.value,
      child: Transform.translate(
        offset: Offset(0, 10 * (1 - _chipsAnim.value)),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: AppConstants.features.map((f) {
            return Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    iconMap[f['icon']] ?? Icons.circle,
                    size: 13,
                    color: AppTheme.primaryGreen.withOpacity(0.7),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    f['text'] as String,
                    style: GoogleFonts.tajawal(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Opacity(
      opacity: _cardsAnim.value,
      child: Transform.translate(
        offset: Offset(0, 20 * (1 - _cardsAnim.value)),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth > 400 ? 2 : 1;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: crossAxisCount == 2 ? 2.4 : 4.2,
              ),
              itemCount: AppConstants.quickActions.length,
              itemBuilder: (context, index) {
                final action = AppConstants.quickActions[index];
                return _QuickActionCard(
                  icon: action['icon'] as String,
                  label: action['label'] as String,
                  description: action['description'] as String,
                  color: Color(action['color'] as int),
                  onTap: () => _sendQuickAction(
                    action['description'] as String,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildDisclaimer() {
    return Opacity(
      opacity: _disclaimerAnim.value,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.02),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withOpacity(0.04),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 14,
              color: AppTheme.mutedForeground.withOpacity(0.4),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                AppConstants.disclaimer,
                style: GoogleFonts.tajawal(
                  fontSize: 11,
                  color: AppTheme.mutedForeground.withOpacity(0.4),
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Quick Action Card (matching Next.js gradient card) ─────────
class _QuickActionCard extends StatefulWidget {
  final String icon;
  final String label;
  final String description;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.description,
    required this.color,
    required this.onTap,
  });

  @override
  State<_QuickActionCard> createState() => _QuickActionCardState();
}

class _QuickActionCardState extends State<_QuickActionCard> {
  bool _isHovered = false;

  static const _iconMap = <String, IconData>{
    'scale': Icons.balance_rounded,
    'file_text': Icons.description_outlined,
    'briefcase': Icons.work_outline_rounded,
    'book': Icons.menu_book_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: _isHovered
                ? widget.color.withOpacity(0.08)
                : Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _isHovered
                  ? widget.color.withOpacity(0.25)
                  : Colors.white.withOpacity(0.06),
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: widget.color.withOpacity(0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: widget.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _iconMap[widget.icon] ?? Icons.circle,
                  size: 18,
                  color: widget.color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.label,
                      style: GoogleFonts.tajawal(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withOpacity(0.85),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.tajawal(
                        fontSize: 11,
                        color: AppTheme.mutedForeground.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 12,
                color: _isHovered
                    ? widget.color.withOpacity(0.6)
                    : Colors.white.withOpacity(0.15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
