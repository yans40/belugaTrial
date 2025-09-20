import 'package:flutter/material.dart';
import 'package:belugatrial/theme.dart';
import 'package:belugatrial/game_models.dart';
import 'dart:math';

class ObstacleWidget extends StatefulWidget {
  final AvoidableObstacle obstacle;
  final bool isEchoActive;

  const ObstacleWidget({
    super.key,
    required this.obstacle,
    this.isEchoActive = false,
  });

  @override
  State<ObstacleWidget> createState() => _ObstacleWidgetState();
}

class _ObstacleWidgetState extends State<ObstacleWidget>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _glowController;
  late Animation<double> _floatAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    
    _floatController = AnimationController(
      duration: Duration(milliseconds: 2000 + (widget.obstacle.animationOffset * 1000).toInt()),
      vsync: this,
    )..repeat();
    
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _floatAnimation = Tween<double>(
      begin: -5.0,
      end: 5.0,
    ).animate(CurvedAnimation(
      parent: _floatController,
      curve: Curves.easeInOut,
    ));
    
    _glowAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didUpdateWidget(ObstacleWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isEchoActive && !oldWidget.isEchoActive) {
      _glowController.forward();
    } else if (!widget.isEchoActive && oldWidget.isEchoActive) {
      _glowController.reverse();
    }
  }

  @override
  void dispose() {
    _floatController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_floatAnimation, _glowAnimation]),
      builder: (context, child) {
        return Positioned(
          left: widget.obstacle.x - widget.obstacle.width / 2,
          top: widget.obstacle.y - widget.obstacle.height / 2 + _floatAnimation.value,
          child: Container(
            width: widget.obstacle.width,
            height: widget.obstacle.height,
            decoration: widget.isEchoActive
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(widget.obstacle.width / 4),
                    boxShadow: [
                      BoxShadow(
                        color: _getObstacleColor().withValues(alpha: 0.6 * _glowAnimation.value),
                        blurRadius: 10 * _glowAnimation.value,
                        spreadRadius: 2 * _glowAnimation.value,
                      ),
                    ],
                  )
                : null,
            child: CustomPaint(
              painter: ObstaclePainter(
                type: widget.obstacle.type,
                glowIntensity: _glowAnimation.value,
                animationOffset: widget.obstacle.animationOffset,
              ),
              size: Size(widget.obstacle.width, widget.obstacle.height),
            ),
          ),
        );
      },
    );
  }

  Color _getObstacleColor() {
    switch (widget.obstacle.type) {
      case ObstacleType.rock:
        return Colors.grey.shade600;
      case ObstacleType.coral:
        return Colors.pink.shade300;
      case ObstacleType.jellyfish:
        return Colors.purple.shade300;
      case ObstacleType.seaweed:
        return Colors.green.shade400;
      case ObstacleType.treasure:
        return Colors.yellow.shade600;
    }
  }
}

class ObstaclePainter extends CustomPainter {
  final ObstacleType type;
  final double glowIntensity;
  final double animationOffset;

  ObstaclePainter({
    required this.type,
    required this.glowIntensity,
    required this.animationOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseColor = _getObstacleColor();
    final glowColor = baseColor.withValues(alpha: 0.8 * glowIntensity);

    // Dessine l'effet de lueur si l'écho est actif
    if (glowIntensity > 0) {
      final glowPaint = Paint()
        ..color = glowColor
        ..style = PaintingStyle.fill;

      canvas.drawCircle(center, size.width / 2 * 1.2, glowPaint);
    }

    // Dessine l'obstacle selon son type
    _drawObstacle(canvas, center, size, baseColor);
  }

  void _drawObstacle(Canvas canvas, Offset center, Size size, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    switch (type) {
      case ObstacleType.rock:
        _drawRock(canvas, center, size, paint);
        break;
      case ObstacleType.coral:
        _drawCoral(canvas, center, size, paint);
        break;
      case ObstacleType.jellyfish:
        _drawJellyfish(canvas, center, size, paint);
        break;
      case ObstacleType.seaweed:
        _drawSeaweed(canvas, center, size, paint);
        break;
      case ObstacleType.treasure:
        _drawTreasure(canvas, center, size, paint);
        break;
    }
  }

  void _drawRock(Canvas canvas, Offset center, Size size, Paint paint) {
    // Dessine un rocher irrégulier
    final path = Path();
    final radius = size.width / 2;
    
    for (int i = 0; i < 8; i++) {
      final angle = (i * pi / 4) + animationOffset;
      final currentRadius = radius * (0.7 + 0.3 * sin(angle * 3));
      final x = center.dx + cos(angle) * currentRadius;
      final y = center.dy + sin(angle) * currentRadius;
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    
    canvas.drawPath(path, paint);
  }

  void _drawCoral(Canvas canvas, Offset center, Size size, Paint paint) {
    // Dessine un corail avec des branches
    final branchPaint = Paint()
      ..color = paint.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    // Branche principale
    canvas.drawLine(
      Offset(center.dx, center.dy + size.height / 2),
      Offset(center.dx, center.dy - size.height / 2),
      branchPaint,
    );

    // Branches latérales
    for (int i = 0; i < 3; i++) {
      final y = center.dy - size.height / 2 + (i + 1) * size.height / 4;
      final length = size.width / 3;
      
      canvas.drawLine(
        Offset(center.dx, y),
        Offset(center.dx + length * (i % 2 == 0 ? 1 : -1), y - 10),
        branchPaint,
      );
    }
  }

  void _drawJellyfish(Canvas canvas, Offset center, Size size, Paint paint) {
    // Corps de la méduse
    final bodyRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy - size.height / 4),
      width: size.width * 0.8,
      height: size.height * 0.6,
    );
    
    canvas.drawOval(bodyRect, paint);

    // Tentacules
    final tentaclePaint = Paint()
      ..color = paint.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (int i = 0; i < 4; i++) {
      final x = center.dx - size.width / 3 + i * size.width / 6;
      final path = Path();
      path.moveTo(x, center.dy + size.height / 4);
      
      for (int j = 0; j < 3; j++) {
        final y = center.dy + size.height / 4 + j * size.height / 6;
        final offsetX = sin(animationOffset + j) * 5;
        path.lineTo(x + offsetX, y);
      }
      
      canvas.drawPath(path, tentaclePaint);
    }
  }

  void _drawSeaweed(Canvas canvas, Offset center, Size size, Paint paint) {
    // Dessine une algue ondulante
    final seaweedPaint = Paint()
      ..color = paint.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    final path = Path();
    path.moveTo(center.dx, center.dy + size.height / 2);
    
    for (int i = 0; i < 10; i++) {
      final y = center.dy + size.height / 2 - i * size.height / 10;
      final x = center.dx + sin(animationOffset * 2 + i * 0.5) * size.width / 4;
      path.lineTo(x, y);
    }
    
    canvas.drawPath(path, seaweedPaint);
  }

  void _drawTreasure(Canvas canvas, Offset center, Size size, Paint paint) {
    // Dessine un trésor (coffre)
    final treasurePaint = Paint()
      ..color = paint.color
      ..style = PaintingStyle.fill;

    // Corps du coffre
    final chestRect = Rect.fromCenter(
      center: center,
      width: size.width * 0.8,
      height: size.height * 0.6,
    );
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(chestRect, Radius.circular(size.width * 0.1)),
      treasurePaint,
    );

    // Couvercle
    final lidRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy - size.height * 0.2),
      width: size.width * 0.8,
      height: size.height * 0.3,
    );
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(lidRect, Radius.circular(size.width * 0.1)),
      treasurePaint,
    );

    // Serrure
    final lockPaint = Paint()
      ..color = Colors.brown
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(center.dx, center.dy - size.height * 0.1),
      size.width * 0.1,
      lockPaint,
    );
  }

  Color _getObstacleColor() {
    switch (type) {
      case ObstacleType.rock:
        return Colors.grey.shade600;
      case ObstacleType.coral:
        return Colors.pink.shade300;
      case ObstacleType.jellyfish:
        return Colors.purple.shade300;
      case ObstacleType.seaweed:
        return Colors.green.shade400;
      case ObstacleType.treasure:
        return Colors.yellow.shade600;
    }
  }

  @override
  bool shouldRepaint(covariant ObstaclePainter oldDelegate) {
    return oldDelegate.glowIntensity != glowIntensity ||
           oldDelegate.animationOffset != animationOffset;
  }
}
