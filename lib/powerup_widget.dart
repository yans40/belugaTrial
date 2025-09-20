import 'package:flutter/material.dart';
import 'package:belugatrial/theme.dart';
import 'package:belugatrial/game_models.dart';
import 'dart:math';

class PowerUpWidget extends StatefulWidget {
  final PowerUp powerUp;
  final bool isCollected;

  const PowerUpWidget({
    super.key,
    required this.powerUp,
    this.isCollected = false,
  });

  @override
  State<PowerUpWidget> createState() => _PowerUpWidgetState();
}

class _PowerUpWidgetState extends State<PowerUpWidget>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _glowController;
  late Animation<double> _floatAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    
    _floatController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();
    
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    
    _floatAnimation = Tween<double>(
      begin: -10.0,
      end: 10.0,
    ).animate(CurvedAnimation(
      parent: _floatController,
      curve: Curves.easeInOut,
    ));
    
    _glowAnimation = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _floatController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isCollected) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: Listenable.merge([_floatAnimation, _glowAnimation]),
      builder: (context, child) {
        return Positioned(
          left: widget.powerUp.x - widget.powerUp.size / 2,
          top: widget.powerUp.y - widget.powerUp.size / 2 + _floatAnimation.value,
          child: Container(
            width: widget.powerUp.size,
            height: widget.powerUp.size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.powerUp.size / 2),
              boxShadow: [
                BoxShadow(
                  color: _getPowerUpColor().withValues(alpha: 0.6 * _glowAnimation.value),
                  blurRadius: 15 * _glowAnimation.value,
                  spreadRadius: 3 * _glowAnimation.value,
                ),
              ],
            ),
            child: CustomPaint(
              painter: PowerUpPainter(
                type: widget.powerUp.type,
                glowIntensity: _glowAnimation.value,
                animationOffset: widget.powerUp.animationOffset,
              ),
              size: Size(widget.powerUp.size, widget.powerUp.size),
            ),
          ),
        );
      },
    );
  }

  Color _getPowerUpColor() {
    switch (widget.powerUp.type) {
      case PowerUpType.speedBoost:
        return Colors.yellow;
      case PowerUpType.shield:
        return Colors.blue;
      case PowerUpType.enhancedEcho:
        return Colors.cyan;
      case PowerUpType.scoreMultiplier:
        return Colors.orange;
      case PowerUpType.fishMagnet:
        return Colors.purple;
    }
  }
}

class PowerUpPainter extends CustomPainter {
  final PowerUpType type;
  final double glowIntensity;
  final double animationOffset;

  PowerUpPainter({
    required this.type,
    required this.glowIntensity,
    required this.animationOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Couleur de base du power-up
    final baseColor = _getPowerUpColor();
    final glowColor = baseColor.withValues(alpha: 0.8 * glowIntensity);

    // Dessine l'effet de lueur
    final glowPaint = Paint()
      ..color = glowColor
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius * 1.2, glowPaint);

    // Dessine le power-up principal
    final mainPaint = Paint()
      ..color = baseColor
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius * 0.8, mainPaint);

    // Dessine l'icône selon le type
    _drawPowerUpIcon(canvas, center, radius, baseColor);
  }

  void _drawPowerUpIcon(Canvas canvas, Offset center, double radius, Color color) {
    final iconPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill
      ..strokeWidth = 2;

    switch (type) {
      case PowerUpType.speedBoost:
        _drawLightning(canvas, center, radius, iconPaint);
        break;
      case PowerUpType.shield:
        _drawShield(canvas, center, radius, iconPaint);
        break;
      case PowerUpType.enhancedEcho:
        _drawEcho(canvas, center, radius, iconPaint);
        break;
      case PowerUpType.scoreMultiplier:
        _drawStar(canvas, center, radius, iconPaint);
        break;
      case PowerUpType.fishMagnet:
        _drawMagnet(canvas, center, radius, iconPaint);
        break;
    }
  }

  void _drawLightning(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    final iconSize = radius * 0.6;
    
    // Forme d'éclair stylisée
    path.moveTo(center.dx - iconSize * 0.3, center.dy - iconSize * 0.5);
    path.lineTo(center.dx + iconSize * 0.2, center.dy - iconSize * 0.2);
    path.lineTo(center.dx - iconSize * 0.1, center.dy);
    path.lineTo(center.dx + iconSize * 0.3, center.dy + iconSize * 0.5);
    path.lineTo(center.dx - iconSize * 0.1, center.dy + iconSize * 0.2);
    path.lineTo(center.dx + iconSize * 0.2, center.dy);
    path.close();
    
    canvas.drawPath(path, paint);
  }

  void _drawShield(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    final iconSize = radius * 0.6;
    
    // Forme de bouclier
    path.moveTo(center.dx, center.dy - iconSize * 0.5);
    path.quadraticBezierTo(
      center.dx - iconSize * 0.4, center.dy - iconSize * 0.2,
      center.dx - iconSize * 0.4, center.dy + iconSize * 0.2,
    );
    path.quadraticBezierTo(
      center.dx - iconSize * 0.2, center.dy + iconSize * 0.4,
      center.dx, center.dy + iconSize * 0.3,
    );
    path.quadraticBezierTo(
      center.dx + iconSize * 0.2, center.dy + iconSize * 0.4,
      center.dx + iconSize * 0.4, center.dy + iconSize * 0.2,
    );
    path.quadraticBezierTo(
      center.dx + iconSize * 0.4, center.dy - iconSize * 0.2,
      center.dx, center.dy - iconSize * 0.5,
    );
    
    canvas.drawPath(path, paint);
  }

  void _drawEcho(Canvas canvas, Offset center, double radius, Paint paint) {
    // Dessine des cercles concentriques pour l'écho
    for (int i = 1; i <= 3; i++) {
      final echoRadius = radius * 0.2 * i;
      final echoPaint = Paint()
        ..color = Colors.white.withValues(alpha: 1.0 - (i * 0.3))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      
      canvas.drawCircle(center, echoRadius, echoPaint);
    }
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    final iconSize = radius * 0.6;
    final outerRadius = iconSize;
    final innerRadius = iconSize * 0.4;
    
    // Dessine une étoile à 5 branches
    for (int i = 0; i < 10; i++) {
      final angle = (i * pi / 5) - pi / 2;
      final currentRadius = i.isEven ? outerRadius : innerRadius;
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

  void _drawMagnet(Canvas canvas, Offset center, double radius, Paint paint) {
    // Dessine un aimant stylisé
    final iconSize = radius * 0.6;
    
    // Corps de l'aimant
    final magnetRect = Rect.fromCenter(
      center: center,
      width: iconSize * 0.8,
      height: iconSize * 0.4,
    );
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(magnetRect, Radius.circular(iconSize * 0.1)),
      paint,
    );
    
    // Lignes de champ magnétique
    final fieldPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    
    for (int i = 0; i < 3; i++) {
      final startY = center.dy - iconSize * 0.3 + i * iconSize * 0.1;
      final endY = center.dy + iconSize * 0.3 - i * iconSize * 0.1;
      
      canvas.drawLine(
        Offset(center.dx - iconSize * 0.6, startY),
        Offset(center.dx + iconSize * 0.6, endY),
        fieldPaint,
      );
    }
  }

  Color _getPowerUpColor() {
    switch (type) {
      case PowerUpType.speedBoost:
        return Colors.yellow;
      case PowerUpType.shield:
        return Colors.blue;
      case PowerUpType.enhancedEcho:
        return Colors.cyan;
      case PowerUpType.scoreMultiplier:
        return Colors.orange;
      case PowerUpType.fishMagnet:
        return Colors.purple;
    }
  }

  @override
  bool shouldRepaint(covariant PowerUpPainter oldDelegate) {
    return oldDelegate.glowIntensity != glowIntensity ||
           oldDelegate.animationOffset != animationOffset;
  }
}

// Widget pour afficher les power-ups actifs
class ActivePowerUpDisplay extends StatelessWidget {
  final List<ActivePowerUp> activePowerUps;

  const ActivePowerUpDisplay({
    super.key,
    required this.activePowerUps,
  });

  @override
  Widget build(BuildContext context) {
    if (activePowerUps.isEmpty) return const SizedBox.shrink();

    return Positioned(
      top: 100,
      right: 20,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: DarkModeColors.oceanMid.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: activePowerUps.map((powerUp) {
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: _getPowerUpColor(powerUp.type),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        _getPowerUpEmoji(powerUp.type),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 60,
                    child: LinearProgressIndicator(
                      value: 1.0 - powerUp.progress,
                      backgroundColor: DarkModeColors.oceanDeep,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _getPowerUpColor(powerUp.type),
                      ),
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

  Color _getPowerUpColor(PowerUpType type) {
    switch (type) {
      case PowerUpType.speedBoost:
        return Colors.yellow;
      case PowerUpType.shield:
        return Colors.blue;
      case PowerUpType.enhancedEcho:
        return Colors.cyan;
      case PowerUpType.scoreMultiplier:
        return Colors.orange;
      case PowerUpType.fishMagnet:
        return Colors.purple;
    }
  }

  String _getPowerUpEmoji(PowerUpType type) {
    switch (type) {
      case PowerUpType.speedBoost:
        return '⚡';
      case PowerUpType.shield:
        return '🛡️';
      case PowerUpType.enhancedEcho:
        return '🔊';
      case PowerUpType.scoreMultiplier:
        return '⭐';
      case PowerUpType.fishMagnet:
        return '🐟';
    }
  }
}
