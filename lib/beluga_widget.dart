import 'package:flutter/material.dart';
import 'package:belugatrial/theme.dart';
import 'dart:math';

class BelugaWidget extends StatefulWidget {
  final double y; // Position Y (0.0 à 1.0)
  final double velocity; // Vélocité verticale
  final bool isEchoActive;

  const BelugaWidget({
    super.key,
    required this.y,
    required this.velocity,
    required this.isEchoActive,
  });

  @override
  State<BelugaWidget> createState() => _BelugaWidgetState();
}

class _BelugaWidgetState extends State<BelugaWidget>
    with TickerProviderStateMixin {
  late AnimationController _swimController;
  late AnimationController _glowController;
  late Animation<double> _swimAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    
    _swimController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _swimAnimation = Tween<double>(
      begin: -0.05,
      end: 0.05,
    ).animate(CurvedAnimation(
      parent: _swimController,
      curve: Curves.easeInOut,
    ));
    
    _glowAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeOut,
    ));
  }

  @override
  void didUpdateWidget(BelugaWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isEchoActive && !oldWidget.isEchoActive) {
      _glowController.forward(from: 0.0);
    } else if (!widget.isEchoActive && oldWidget.isEchoActive) {
      _glowController.reverse();
    }
  }

  @override
  void dispose() {
    _swimController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final belugaScreenY = widget.y * screenHeight;

    return AnimatedBuilder(
      animation: Listenable.merge([_swimAnimation, _glowAnimation]),
      builder: (context, child) {
        // Calcule la rotation basée sur la vélocité
        final rotationAngle = widget.velocity * 0.15; // Rotation plus subtile
        
        return Positioned(
          left: 100,
          top: belugaScreenY - 12.5 + _swimAnimation.value * 5,
          child: Container(
            decoration: widget.isEchoActive
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: DarkModeColors.echoBlue.withValues(
                          alpha: 0.6 * _glowAnimation.value,
                        ),
                        blurRadius: 20 * _glowAnimation.value,
                        spreadRadius: 5 * _glowAnimation.value,
                      ),
                    ],
                  )
                : null,
            child: Transform.rotate(
              angle: rotationAngle,
              child: CustomPaint(
                painter: BelugaPainter(
                  swimOffset: _swimAnimation.value,
                  glowIntensity: _glowAnimation.value,
                  isEchoActive: widget.isEchoActive,
                ),
                size: const Size(50, 25),
              ),
            ),
          ),
        );
      },
    );
  }
}

class BelugaPainter extends CustomPainter {
  final double swimOffset;
  final double glowIntensity;
  final bool isEchoActive;

  BelugaPainter({
    required this.swimOffset,
    required this.glowIntensity,
    required this.isEchoActive,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = DarkModeColors.belugaWhite
      ..style = PaintingStyle.fill;

    final shadowPaint = Paint()
      ..color = DarkModeColors.belugaWhite.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    // Dessine l'ombre du beluga
    _drawBelugaShape(canvas, size, shadowPaint, 2, 2);
    
    // Dessine le corps principal du beluga
    _drawBelugaShape(canvas, size, paint, 0, 0);

    // Dessine l'œil
    final eyePaint = Paint()
      ..color = DarkModeColors.oceanDeep
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(size.width * 0.7, size.height * 0.4),
      3,
      eyePaint,
    );

    // Effet de lueur quand l'écholocalisation est active
    if (isEchoActive && glowIntensity > 0) {
      final echoPaint = Paint()
        ..color = DarkModeColors.echoBlue.withValues(alpha: 0.3 * glowIntensity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      // Dessine des cercles concentriques autour de la tête du beluga
      for (int i = 1; i <= 3; i++) {
        canvas.drawCircle(
          Offset(size.width * 0.8, size.height * 0.5),
          15.0 * i * glowIntensity,
          echoPaint,
        );
      }
    }
  }

  void _drawBelugaShape(Canvas canvas, Size size, Paint paint, double offsetX, double offsetY) {
    final path = Path();
    
    // Corps principal (forme de poisson stylisée)
    final bodyRect = Rect.fromLTWH(
      offsetX,
      offsetY + size.height * 0.2,
      size.width * 0.7,
      size.height * 0.6,
    );
    
    path.addRRect(RRect.fromRectAndRadius(
      bodyRect,
      Radius.circular(bodyRect.height * 0.5),
    ));
    
    // Tête arrondie
    final headRect = Rect.fromLTWH(
      offsetX + size.width * 0.6,
      offsetY + size.height * 0.1,
      size.width * 0.35,
      size.height * 0.8,
    );
    
    path.addRRect(RRect.fromRectAndRadius(
      headRect,
      Radius.circular(headRect.height * 0.5),
    ));
    
    // Queue
    final tailPath = Path();
    tailPath.moveTo(offsetX, offsetY + size.height * 0.5);
    tailPath.lineTo(offsetX - 15 + swimOffset * 5, offsetY + size.height * 0.3);
    tailPath.lineTo(offsetX - 12 + swimOffset * 3, offsetY + size.height * 0.5);
    tailPath.lineTo(offsetX - 15 + swimOffset * 5, offsetY + size.height * 0.7);
    tailPath.close();
    
    path.addPath(tailPath, Offset.zero);
    
    // Nageoires
    final finPath = Path();
    finPath.moveTo(offsetX + size.width * 0.2, offsetY + size.height * 0.7);
    finPath.lineTo(offsetX + size.width * 0.1 + swimOffset * 3, offsetY + size.height * 0.9);
    finPath.lineTo(offsetX + size.width * 0.3, offsetY + size.height * 0.8);
    finPath.close();
    
    path.addPath(finPath, Offset.zero);
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant BelugaPainter oldDelegate) {
    return oldDelegate.swimOffset != swimOffset ||
           oldDelegate.glowIntensity != glowIntensity ||
           oldDelegate.isEchoActive != isEchoActive;
  }
}