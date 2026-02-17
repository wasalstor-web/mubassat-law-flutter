import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mubassat_law/config/theme.dart';
import 'package:mubassat_law/config/constants.dart';
import 'package:mubassat_law/screens/chat_screen.dart';
import 'package:provider/provider.dart';
import 'package:mubassat_law/providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainCtrl;
  late AnimationController _pulseCtrl;
  late AnimationController _particleCtrl;

  late Animation<double> _logoScale, _logoOpacity;
  late Animation<double> _ringExpand, _ringFade;
  late Animation<double> _titleSlide, _titleOpacity;
  late Animation<double> _subtitleOpacity;
  late Animation<double> _chipsOpacity;
  late Animation<double> _progressOpacity;
  late Animation<double> _footerOpacity;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();

    _mainCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2800));

    _pulseCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2000))
      ..repeat(reverse: true);

    _particleCtrl = AnimationController(
      vsync: this, duration: const Duration(seconds: 12))
      ..repeat();

    _logoScale = Tween(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _mainCtrl,
      curve: const Interval(0.0, 0.35, curve: Curves.easeOutBack)));
    _logoOpacity = Tween(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _mainCtrl,
      curve: const Interval(0.0, 0.25, curve: Curves.easeOut)));

    _ringExpand = Tween(begin: 0.3, end: 1.6).animate(CurvedAnimation(
      parent: _mainCtrl,
      curve: const Interval(0.12, 0.5, curve: Curves.easeOutCubic)));
    _ringFade = Tween(begin: 0.6, end: 0.0).animate(CurvedAnimation(
      parent: _mainCtrl,
      curve: const Interval(0.12, 0.5, curve: Curves.easeOut)));

    _titleSlide = Tween(begin: 28.0, end: 0.0).animate(CurvedAnimation(
      parent: _mainCtrl,
      curve: const Interval(0.28, 0.55, curve: Curves.easeOutCubic)));
    _titleOpacity = Tween(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _mainCtrl,
      curve: const Interval(0.28, 0.5, curve: Curves.easeOut)));

    _subtitleOpacity = Tween(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _mainCtrl,
      curve: const Interval(0.42, 0.65, curve: Curves.easeOut)));

    _chipsOpacity = Tween(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _mainCtrl,
      curve: const Interval(0.55, 0.75, curve: Curves.easeOut)));

    _progressOpacity = Tween(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _mainCtrl,
      curve: const Interval(0.65, 0.85, curve: Curves.easeOut)));

    _footerOpacity = Tween(begin: 0.0, end: 0.5).animate(CurvedAnimation(
      parent: _mainCtrl,
      curve: const Interval(0.75, 0.95, curve: Curves.easeOut)));

    _pulse = Tween(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _mainCtrl.forward();
    Future.delayed(AppConstants.splashDuration, _navigateToChat);
  }

  void _navigateToChat() {
    if (!mounted) return;
    context.read<AuthProvider>().loginAsGuest();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const ChatScreen(),
        transitionsBuilder: (_, anim, __, child) => FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeInOut),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 700),
      ),
    );
  }

  @override
  void dispose() {
    _mainCtrl.dispose();
    _pulseCtrl.dispose();
    _particleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppTheme.surfaceDark,
      body: Stack(
        children: [
          // Particle field
          CustomPaint(
            painter: _ParticlePainter(animation: _particleCtrl),
            size: Size.infinite,
          ),

          // Ambient glow top-left (matching Next.js bg-green-400/8 blur-[100px])
          Positioned(
            top: size.height * 0.12,
            left: size.width * 0.05,
            child: _ambientGlow(280, AppTheme.primaryGreen, 0.06),
          ),

          // Ambient glow bottom-right
          Positioned(
            bottom: size.height * 0.12,
            right: -40,
            child: _ambientGlow(320, AppTheme.accent, 0.04),
          ),

          // Center glow (matching Next.js from-green-300/5 blur-[120px])
          Center(
            child: _ambientGlow(500, AppTheme.primaryGreen, 0.03),
          ),

          // Main content
          Center(
            child: AnimatedBuilder(
              animation: Listenable.merge([_mainCtrl, _pulseCtrl]),
              builder: (context, _) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildLogo(),
                  const SizedBox(height: 36),
                  _buildTitle(),
                  const SizedBox(height: 10),
                  _buildSubtitle(),
                  const SizedBox(height: 26),
                  _buildFeatureChips(),
                  const SizedBox(height: 42),
                  _buildProgress(),
                ],
              ),
            ),
          ),

          // Footer
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _ambientGlow(double size, Color color, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withOpacity(opacity), Colors.transparent],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Opacity(
      opacity: _logoOpacity.value,
      child: Transform.scale(
        scale: _logoScale.value,
        child: SizedBox(
          width: 140,
          height: 140,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Ring burst
              Transform.scale(
                scale: _ringExpand.value,
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(34),
                    border: Border.all(
                      color: AppTheme.primaryGreen
                          .withOpacity(_ringFade.value),
                      width: 1.5,
                    ),
                  ),
                ),
              ),

              // Pulsing outer glow
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(34),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryGreen
                          .withOpacity(0.2 * _pulse.value),
                      blurRadius: 40 * _pulse.value,
                      spreadRadius: 6 * _pulse.value,
                    ),
                  ],
                ),
              ),

              // Main logo (matching Next.js rounded-[22px] bg-gradient)
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryGreen.withOpacity(0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 84,
                      height: 84,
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
                      size: 44,
                    ),
                  ],
                ),
              ),

              // AI sparkle badge (matching Next.js SparklesIcon badge)
              Positioned(
                bottom: 14,
                right: 14,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF10B981), Color(0xFF059669)],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.surfaceDark,
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.emerald500.withOpacity(0.3),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Opacity(
      opacity: _titleOpacity.value,
      child: Transform.translate(
        offset: Offset(0, _titleSlide.value),
        child: RichText(
          text: TextSpan(children: [
            TextSpan(
              text: 'مبسط ',
              style: GoogleFonts.tajawal(
                fontSize: 44,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: -0.5,
                height: 1.1,
              ),
            ),
            TextSpan(
              text: 'LAW',
              style: GoogleFonts.tajawal(
                fontSize: 44,
                fontWeight: FontWeight.w900,
                foreground: Paint()
                  ..shader = const LinearGradient(
                    colors: [
                      Color(0xFF16A34A),
                      Color(0xFF10B981),
                      Color(0xFF14B8A6),
                    ],
                  ).createShader(const Rect.fromLTWH(0, 0, 120, 55)),
                letterSpacing: 2,
                height: 1.1,
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    return Opacity(
      opacity: _subtitleOpacity.value,
      child: Text(
        AppConstants.appDescription,
        style: GoogleFonts.tajawal(
          fontSize: 15,
          color: Colors.white.withOpacity(0.4),
          fontWeight: FontWeight.w400,
          height: 1.6,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildFeatureChips() {
    return Opacity(
      opacity: _chipsOpacity.value,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: AppConstants.features.map((f) {
          final iconMap = <String, IconData>{
            'shield': Icons.shield_outlined,
            'gavel': Icons.gavel_rounded,
            'sparkles': Icons.auto_awesome_rounded,
          };
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
                  color: AppTheme.primaryGreen.withOpacity(0.8),
                ),
                const SizedBox(width: 6),
                Text(
                  f['text'] as String,
                  style: GoogleFonts.tajawal(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildProgress() {
    return Opacity(
      opacity: _progressOpacity.value,
      child: Column(
        children: [
          SizedBox(
            width: 160,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                backgroundColor: AppTheme.borderDark.withOpacity(0.3),
                valueColor: AlwaysStoppedAnimation(
                  AppTheme.primaryGreen.withOpacity(0.6)),
                minHeight: 2.5,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryGreen.withOpacity(0.4),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'جاري التحميل...',
                style: GoogleFonts.tajawal(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.25),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Positioned(
      bottom: 36,
      left: 0,
      right: 0,
      child: AnimatedBuilder(
        animation: _mainCtrl,
        builder: (context, _) => Opacity(
          opacity: _footerOpacity.value,
          child: Text(
            'Powered by AI  •  v${AppConstants.appVersion}',
            textAlign: TextAlign.center,
            style: GoogleFonts.tajawal(
              fontSize: 11,
              color: Colors.white.withOpacity(0.2),
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Particle System ────────────────────────────────────────────
class _ParticlePainter extends CustomPainter {
  final Animation<double> animation;
  final List<_Particle> particles;

  _ParticlePainter({required this.animation})
      : particles = List.generate(40, (_) => _Particle()),
        super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final progress = (animation.value + p.offset) % 1.0;
      final x = p.x * size.width;
      final y = size.height * (1.0 - progress);
      final opacity = (sin(progress * pi) * p.opacity).clamp(0.0, 1.0);

      canvas.drawCircle(
        Offset(x, y),
        p.radius,
        Paint()
          ..color = (p.isAccent ? AppTheme.accent : AppTheme.primaryGreen)
              .withOpacity(opacity)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, p.radius * 2.5),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _Particle {
  final double x, offset, radius, opacity;
  final bool isAccent;

  _Particle()
      : x = Random().nextDouble(),
        offset = Random().nextDouble(),
        radius = Random().nextDouble() * 2.5 + 0.5,
        opacity = Random().nextDouble() * 0.12 + 0.03,
        isAccent = Random().nextBool();
}
