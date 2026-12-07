import 'dart:ui';
import 'package:flutter/material.dart';
import 'login_page.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  static const Color darkGreen = Color(0xFF26351C);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromARGB(255, 119, 124, 75),
              Color.fromARGB(255, 115, 121, 62),
              Color.fromARGB(255, 50, 54, 14),
            ],
            stops: [0.0, 0.42, 1.0],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _LeafPatternPainter(),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 30,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    const Text(
                      'Fresh Drinks,\nBetter You',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Refreshing drinks crafted with natural\n'
                      'ingredients to brighten your day.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: const Color(0xFFE0E2C3)
                            .withValues(alpha: 0.85),
                        fontSize: 12.5,
                        height: 1.0,
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return Center(
                            child: Transform.scale(
                              scale: 2.50,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  ImageFiltered(
                                    imageFilter: ImageFilter.blur(
                                      sigmaX: 12,
                                      sigmaY: 12,
                                    ),
                                    child: Image.asset(
                                      'assets/images/drink.png',
                                      width: constraints.maxWidth,
                                      height: constraints.maxHeight,
                                      fit: BoxFit.contain,
                                      alignment: Alignment.center,
                                      color: Colors.black.withValues(
                                        alpha: 0.25,
                                      ),
                                      colorBlendMode: BlendMode.srcIn,
                                    ),
                                  ),
                                  Image.asset(
                                    'assets/images/drink.png',
                                    width: constraints.maxWidth,
                                    height: constraints.maxHeight,
                                    fit: BoxFit.contain,
                                    alignment: Alignment.center,
                                    errorBuilder: (
                                      context,
                                      error,
                                      stackTrace,
                                    ) {
                                      return const Icon(
                                        Icons.image_not_supported_outlined,
                                        size: 70,
                                        color: darkGreen,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            PageRouteBuilder(
                              pageBuilder: (
                                context,
                                animation,
                                secondaryAnimation,
                              ) =>
                                  const LoginPage(),
                              transitionDuration: Duration.zero,
                              reverseTransitionDuration: Duration.zero,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          'Get Started',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LeafPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final leafPaint = Paint()
      ..color = const Color.fromARGB(255, 22, 26, 1)
          .withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;

    final veinPaint = Paint()
      ..color = const Color.fromARGB(255, 229, 241, 175)
          .withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;

    final leftLeaves = [
      (Offset(26, size.height * 0.14), 0.55, 0.95),
      (Offset(48, size.height * 0.26), 1.0, 0.7),
      (Offset(22, size.height * 0.39), 0.45, 1.05),
      (Offset(44, size.height * 0.52), 0.9, 0.72),
      (Offset(26, size.height * 0.65), 0.5, 0.95),
      (Offset(42, size.height * 0.77), 1.05, 0.65),
    ];

    final rightLeaves = [
      (Offset(size.width - 26, size.height * 0.16), -0.55, 0.95),
      (Offset(size.width - 48, size.height * 0.28), -1.0, 0.7),
      (Offset(size.width - 22, size.height * 0.41), -0.45, 1.05),
      (Offset(size.width - 44, size.height * 0.54), -0.9, 0.72),
      (Offset(size.width - 26, size.height * 0.67), -0.5, 0.95),
    ];

    for (final leaf in [...leftLeaves, ...rightLeaves]) {
      _drawLeaf(
        canvas,
        leaf.$1,
        leaf.$2,
        leaf.$3,
        leafPaint,
        veinPaint,
      );
    }
  }

  void _drawLeaf(
    Canvas canvas,
    Offset position,
    double angle,
    double scale,
    Paint fill,
    Paint vein,
  ) {
    canvas.save();

    canvas.translate(position.dx, position.dy);
    canvas.rotate(angle);
    canvas.scale(scale);

    final path = Path()
      ..moveTo(0, -34)
      ..quadraticBezierTo(24, -10, 18, 22)
      ..quadraticBezierTo(6, 36, 0, 42)
      ..quadraticBezierTo(-6, 36, -18, 22)
      ..quadraticBezierTo(-24, -10, 0, -34)
      ..close();

    canvas.drawPath(path, fill);

    canvas.drawLine(
      const Offset(0, -24),
      const Offset(0, 36),
      vein,
    );

    canvas.drawLine(
      const Offset(0, -6),
      const Offset(10, -14),
      vein,
    );

    canvas.drawLine(
      const Offset(0, 6),
      const Offset(-11, -3),
      vein,
    );

    canvas.drawLine(
      const Offset(0, 18),
      const Offset(9, 10),
      vein,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}