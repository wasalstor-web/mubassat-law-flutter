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
  late AnimationController _mainController;
  late AnimationController _pulseController;
  late AnimationController _particleController;

  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _titleSlide;
  late Animation<double> _titleOpacity;
  late Animation<double> _subtitleOpacity;
  late Animation<double> _progressOpacity;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();

    // Main animation controller — 2.5s total
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    // Pulse animation for logo glow
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    // Particle controller
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    // Staggered animations
    _logoScale = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOutBack),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
      ),
    );

    _titleSlide = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.25, 0.55, curve: Curves.easeOutCubic),
      ),
    );

    _titleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.25, 0.5, curve: Curves.easeOut),
      ),
    );

    _subtitleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.45, 0.7, curve: Curves.easeOut),
      ),
    );

    _progressOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.6, 0.8, curve: Curves.easeOut),
      ),
    );

    _pulse = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _mainController.forward();

    // Navigate after splash
    Future.delayed(AppConstants.splashDuration, () {
      if (mounted) {
        context.read<AuthProvider>().loginAsGuest();
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const ChatScreen(),
            transitionsBuilder: (_, animation, __, child) {
              return FadeTransition(
                opacity: CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeInOut,
                ),
                child: child,
              );
            },
            transitionDuration: const Duration(milliseconds: 600),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    _pulseController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceDark,
      body: Stack(
        children: [
          // Animated particles background
          CustomPaint(
            painter: _ParticlePainter(animation: _particleController),
            size: Size.infinite,
          ),

          // Radial gradient overlay
          Center(
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.primaryGreen.withOpacity(0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Main content
          Center(
            child: AnimatedBuilder(
              animation: _mainController,
              builder: (context, child) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo with glow
                    Opacity(
                      opacity: _logoOpacity.value,
                      child: Transform.scale(
                        scale: _logoScale.value,
                        child: AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, child) {
                            return Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primaryGreen
                                        .withOpacity(0.3 * _pulse.value),
                                    blurRadius: 30 * _pulse.value,
                                    spreadRadius: 5 * _pulse.value,
                                  ),
                                  BoxShadow(
                                    color: AppTheme.accent
                                        .withOpacity(0.15 * _pulse.value),
                                    blurRadius: 60 * _pulse.value,
                                    spreadRadius: 10 * _pulse.value,
                                  ),
                                ],
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Decorative ring
                                  Container(
                                    width: 90,
                                    height: 90,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(26),
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.2),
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
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Title
                    Opacity(
                      opacity: _titleOpacity.value,
                      child: Transform.translate(
                        offset: Offset(0, _titleSlide.value),
                        child: RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'مبسط ',
                                style: GoogleFonts.tajawal(
                                  fontSize: 42,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -0.5,
                                  height: 1.1,
                                ),
                              ),
                              TextSpan(
                                text: 'LAW',
                                style: GoogleFonts.tajawal(
                                  fontSize: 42,
                                  fontWeight: FontWeight.w900,
                                  foreground: Paint()
                                    ..shader = const LinearGradient(
                                      colors: [
                                        AppTheme.primaryGreen,
                                        AppTheme.accent,
                                      ],
                                    ).createShader(
                                      const Rect.fromLTWH(0, 0, 100, 50),
                                    ),
                                  letterSpacing: 2,
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Subtitle
                    Opacity(
                      opacity: _subtitleOpacity.value,
                      child: Text(
                        AppConstants.appTagline,
                        style: GoogleFonts.tajawal(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.45),
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),

                    // Loading indicator
                    Opacity(
                      opacity: _progressOpacity.value,
                      child: SizedBox(
                        width: 140,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            backgroundColor:
                                AppTheme.borderDark.withOpacity(0.3),
                            valueColor: AlwaysStoppedAnimation(
                              AppTheme.primaryGreen.withOpacity(0.7),
                            ),
                            minHeight: 2.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          // Bottom branding
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _mainController,
              builder: (context, _) {
                return Opacity(
                  opacity: _progressOpacity.value * 0.4,
                  child: Text(
                    'Powered by AI • ${AppConstants.appVersion}',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.tajawal(
                      fontSize: 11,
                      color: Colors.white38,
                      letterSpacing: 1,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom particle painter for ambient background effect
class _ParticlePainter extends CustomPainter {
  final Animation<double> animation;
  final List<_Particle> particles;

  _ParticlePainter({required this.animation})
      : particles = List.generate(35, (_) => _Particle()),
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
          ..color = AppTheme.primaryGreen.withOpacity(opacity)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, p.radius * 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _Particle {
  final double x;
  final double offset;
  final double radius;
  final double opacity;

  _Particle()
      : x = Random().nextDouble(),
        offset = Random().nextDouble(),
        radius = Random().nextDouble() * 2.5 + 0.5,
        opacity = Random().nextDouble() * 0.15 + 0.05;
}
