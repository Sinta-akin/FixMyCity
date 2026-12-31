// FixMyStreet — Splash View (Apple HIG motion design)
// ponytail: zero force-unwraps, all AnimationControllers disposed

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fixmycity/core/theme.dart';
import 'package:fixmycity/viewmodels/splash_viewmodel.dart';
import 'package:fixmycity/core/di.dart';
import 'package:fixmycity/views/home_view.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _iconScale;
  late Animation<double> _iconTranslateY;
  late Animation<double> _iconOpacity;
  late Animation<double> _titleOpacity;
  late Animation<double> _titleTranslateY;
  late Animation<double> _subtitleOpacity;
  late Animation<double> _subtitleTranslateY;
  late Animation<double> _gridOpacity;
  late Animation<double> _pulseScale;

  bool _initialized = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _iconScale = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _iconTranslateY = Tween<double>(begin: 18, end: 0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _iconOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _titleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.22, 0.67, curve: Curves.easeOutCubic),
      ),
    );
    _titleTranslateY = Tween<double>(begin: 10, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.22, 0.67, curve: Curves.easeOutCubic),
      ),
    );
    _subtitleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.30, 0.75, curve: Curves.easeOutCubic),
      ),
    );
    _subtitleTranslateY = Tween<double>(begin: 10, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.30, 0.75, curve: Curves.easeOutCubic),
      ),
    );
    _gridOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.39, 0.89, curve: Curves.easeOut),
      ),
    );
    _pulseScale = Tween<double>(begin: 0.9, end: 1.15).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.39, 1.0, curve: Curves.easeInOut),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        HapticFeedback.lightImpact();
      }
    });

    _startup();
  }

  Future<void> _startup() async {
    final splashVM = AppDI.instance.splashViewModel;
    await splashVM.initialize();
    if (!mounted) return;
    setState(() {
      _initialized = splashVM.initialized;
      _hasError = splashVM.hasError;
    });
    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;
    _navigateHome();
  }

  void _navigateHome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HomeView(),
        transitionsBuilder: (_, anim, __, child) {
          return FadeTransition(
            opacity: anim,
            child: ScaleTransition(
              scale: Tween<double>(begin: 1.0, end: 1.03).animate(anim),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top-right topographic contour lines (decorative, no state)
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  Positioned(
                    right: 0,
                    top: 0,
                    child: SizedBox(
                      width: 200,
                      height: 200,
                      child: CustomPaint(painter: _TopoContourPainter()),
                    ),
                  ),
                  // Center brand lockup
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Icon pop-up
                        AnimatedBuilder(
                          animation: _controller,
                          builder: (_, child) {
                            return Transform.translate(
                              offset: Offset(0, _iconTranslateY.value),
                              child: Transform.scale(
                                scale: _iconScale.value,
                                child: Opacity(
                                  opacity: _iconOpacity.value,
                                  child: child,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: const LinearGradient(
                                colors: [Color(0xFF007AFF), Color(0xFF2D55)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: const Icon(
                              Icons.location_on,
                              size: 36,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Title: FixMyCity — FixMy (#1C1C1E), City (#007AFF)
                        AnimatedBuilder(
                          animation: _controller,
                          builder: (_, child) {
                            return Transform.translate(
                              offset: Offset(0, _titleTranslateY.value),
                              child: Opacity(
                                opacity: _titleOpacity.value,
                                child: child,
                              ),
                            );
                          },
                          child: const Text.rich(
                            TextSpan(
                              text: 'FixMy',
                              style: TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1C1C1E),
                                letterSpacing: -0.8,
                              ),
                              children: [
                                TextSpan(
                                  text: 'City',
                                  style: TextStyle(
                                    color: Color(0xFF007AFF),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Subtitle
                        AnimatedBuilder(
                          animation: _controller,
                          builder: (_, child) {
                            return Transform.translate(
                              offset: Offset(0, _subtitleTranslateY.value),
                              child: Opacity(
                                opacity: _subtitleOpacity.value,
                                child: child,
                              ),
                            );
                          },
                          child: const Text(
                            'NEPAL CIVIC ACTION & LOCAL MAPPING',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6E6E73),
                              letterSpacing: 1.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Bottom perspective map grid & tagline
            Expanded(
              flex: 2,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (_, child) {
                  return Opacity(
                    opacity: _gridOpacity.value,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        CustomPaint(
                          size: Size(double.infinity, 120),
                          painter: _MapGridPainter(
                            pulseScale: _pulseScale.value,
                            pulseColor: const Color(0xFF007AFF),
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Empowering Local Communities',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1C1C1E),
                          ),
                        ),
                        const Text(
                          'वडा र टोल सुधार',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6E6E73),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(3, (i) {
                            return AnimatedBuilder(
                              animation: _controller,
                              builder: (_, __) {
                                final delay = i * 0.15;
                                final progress =
                                    ((_controller.value - delay) % 1.0)
                                        .clamp(0.0, 1.0);
                                return Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF007AFF)
                                        .withOpacity(progress),
                                    shape: BoxShape.circle,
                                  ),
                                );
                              },
                            );
                          }),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Topographic contour lines — top-right corner, low opacity.
class _TopoContourPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF007AFF).withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final center = Offset(size.width * 0.7, size.height * 0.3);
    for (int i = 1; i <= 6; i++) {
      final radius = i * 22.0;
      final startAngle = -3.14159 / 2;
      final sweepAngle = 3.14159;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Perspective street grid with glowing location pulse dot — bottom third.
class _MapGridPainter extends CustomPainter {
  final double pulseScale;
  final Color pulseColor;

  _MapGridPainter({
    required this.pulseScale,
    required this.pulseColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFF007AFF).withOpacity(0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    // Horizontal perspective lines converging toward center-top
    for (int i = 0; i <= 6; i++) {
      final y = size.height * (0.1 + i * 0.14);
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y * 0.85),
        gridPaint,
      );
    }

    // Vertical perspective lines
    for (int i = 0; i <= 5; i++) {
      final x = size.width * (0.15 + i * 0.17);
      canvas.drawLine(
        Offset(x, size.height * 0.1),
        Offset(size.width * 0.5, size.height * 0.95),
        gridPaint,
      );
    }

    // Glowing location pulse dot at intersection
    final pulsePaint = Paint()
      ..color = pulseColor.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    final centerX = size.width * 0.5;
    final centerY = size.height * 0.55;
    canvas.drawCircle(
      Offset(centerX, centerY),
      6 * pulseScale,
      pulsePaint,
    );

    // Outer ripple
    canvas.drawCircle(
      Offset(centerX, centerY),
      10 * pulseScale,
      Paint()
        ..color = pulseColor.withOpacity(0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _MapGridPainter oldDelegate) =>
      oldDelegate.pulseScale != pulseScale;
}
