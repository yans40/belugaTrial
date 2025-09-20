import 'package:flutter/material.dart';
import 'package:belugatrial/theme.dart';
import 'package:belugatrial/game_models.dart';
import 'dart:math';

class TerrainWidget extends StatefulWidget {
  final List<TerrainPoint> terrain;
  final bool isEchoActive;
  final double echolocationProgress;
  final double belugaY; // Position Y du beluga (0.0 à 1.0)

  const TerrainWidget({
    super.key,
    required this.terrain,
    required this.isEchoActive,
    required this.echolocationProgress,
    required this.belugaY,
  });

  @override
  State<TerrainWidget> createState() => _TerrainWidgetState();
}

class _TerrainWidgetState extends State<TerrainWidget>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return CustomPaint(
          painter: TerrainPainter(
            terrain: widget.terrain,
            isEchoActive: widget.isEchoActive,
            echolocationProgress: widget.echolocationProgress,
            pulseIntensity: _pulseAnimation.value,
            belugaY: widget.belugaY,
          ),
          size: MediaQuery.of(context).size,
        );
      },
    );
  }
}

class TerrainPainter extends CustomPainter {
  final List<TerrainPoint> terrain;
  final bool isEchoActive;
  final double echolocationProgress;
  final double pulseIntensity;
  final double belugaY; // Position Y du beluga (0.0 à 1.0)

  TerrainPainter({
    required this.terrain,
    required this.isEchoActive,
    required this.echolocationProgress,
    required this.pulseIntensity,
    required this.belugaY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (!isEchoActive) return;

    // Calcule l'opacité basée sur le progrès de l'écholocalisation
    final double baseOpacity = (1.0 - echolocationProgress).clamp(0.0, 1.0);
    
    // Paint pour le terrain principal
    final terrainPaint = Paint()
      ..color = DarkModeColors.echoBlue.withValues(
        alpha: baseOpacity * 0.6,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Paint pour l'effet de pulsation
    final pulsePaint = Paint()
      ..color = DarkModeColors.echoBlue.withValues(
        alpha: baseOpacity * 0.3 * pulseIntensity,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Paint pour les zones dangereuses
    final dangerPaint = Paint()
      ..color = Colors.red.withValues(alpha: baseOpacity * 0.8)
      ..style = PaintingStyle.fill;

    // Dessine les obstacles du haut
    _drawTopTerrain(canvas, size, terrainPaint, pulsePaint, dangerPaint, baseOpacity);
    
    // Dessine les obstacles du bas
    _drawBottomTerrain(canvas, size, terrainPaint, pulsePaint, dangerPaint, baseOpacity);
    
    // Dessine les lignes de connexion pour créer un effet de sonar
    _drawSonarLines(canvas, size, baseOpacity);
    
    // Dessine les ondulations d'écholocalisation
    _drawEchoWaves(canvas, size, baseOpacity);
  }

  void _drawTopTerrain(Canvas canvas, Size size, Paint terrainPaint, Paint pulsePaint, Paint dangerPaint, double opacity) {
    if (terrain.isEmpty) return;

    final topPath = Path();
    final topPulsePath = Path();
    bool firstPoint = true;

    for (final point in terrain) {
      if (point.x > -50 && point.x < size.width + 50) {
        final x = point.x;
        final y = point.topHeight * size.height;

        if (firstPoint) {
          topPath.moveTo(x, 0);
          topPath.lineTo(x, y);
          
          topPulsePath.moveTo(x, 0);
          topPulsePath.lineTo(x, y + 5 * pulseIntensity);
          
          firstPoint = false;
        } else {
          topPath.lineTo(x, y);
          topPulsePath.lineTo(x, y + 5 * pulseIntensity);
        }
      }
    }

    // Dessine l'effet de pulsation en premier
    canvas.drawPath(topPulsePath, pulsePaint);
    
    // Dessine le terrain principal
    canvas.drawPath(topPath, terrainPaint);

    // Ajoute des zones de danger pour les passages étroits
    for (final point in terrain) {
      if (point.x > -50 && point.x < size.width + 50 && point.topHeight > 0.4) {
        final dangerRect = Rect.fromLTWH(
          point.x - 10,
          0,
          20,
          point.topHeight * size.height,
        );
        canvas.drawRect(dangerRect, dangerPaint);
      }
    }
  }

  void _drawBottomTerrain(Canvas canvas, Size size, Paint terrainPaint, Paint pulsePaint, Paint dangerPaint, double opacity) {
    if (terrain.isEmpty) return;

    final bottomPath = Path();
    final bottomPulsePath = Path();
    bool firstPoint = true;

    for (final point in terrain) {
      if (point.x > -50 && point.x < size.width + 50) {
        final x = point.x;
        final y = size.height - (point.bottomHeight * size.height);

        if (firstPoint) {
          bottomPath.moveTo(x, size.height);
          bottomPath.lineTo(x, y);
          
          bottomPulsePath.moveTo(x, size.height);
          bottomPulsePath.lineTo(x, y - 5 * pulseIntensity);
          
          firstPoint = false;
        } else {
          bottomPath.lineTo(x, y);
          bottomPulsePath.lineTo(x, y - 5 * pulseIntensity);
        }
      }
    }

    // Dessine l'effet de pulsation en premier
    canvas.drawPath(bottomPulsePath, pulsePaint);
    
    // Dessine le terrain principal
    canvas.drawPath(bottomPath, terrainPaint);

    // Ajoute des zones de danger pour les passages étroits
    for (final point in terrain) {
      if (point.x > -50 && point.x < size.width + 50 && point.bottomHeight > 0.4) {
        final dangerRect = Rect.fromLTWH(
          point.x - 10,
          size.height - (point.bottomHeight * size.height),
          20,
          point.bottomHeight * size.height,
        );
        canvas.drawRect(dangerRect, dangerPaint);
      }
    }
  }

  void _drawSonarLines(Canvas canvas, Size size, double opacity) {
    final sonarPaint = Paint()
      ..color = DarkModeColors.echoBlue.withValues(alpha: opacity * 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Centre émetteur (position du beluga)
    const belugaX = 125.0; // Position X de la tête du beluga
    final belugaScreenY = belugaY * size.height; // Position Y réelle du beluga

    // Dessine des lignes radiales depuis le beluga vers le terrain
    for (final point in terrain) {
      if (point.x > belugaX && point.x < size.width) {
        // Ligne vers l'obstacle du haut
        canvas.drawLine(
          Offset(belugaX, belugaScreenY),
          Offset(point.x, point.topHeight * size.height),
          sonarPaint,
        );
        
        // Ligne vers l'obstacle du bas
        canvas.drawLine(
          Offset(belugaX, belugaScreenY),
          Offset(point.x, size.height - (point.bottomHeight * size.height)),
          sonarPaint,
        );
      }
    }
  }

  void _drawEchoWaves(Canvas canvas, Size size, double opacity) {
    final wavePaint = Paint()
      ..color = DarkModeColors.echoBlue.withValues(alpha: opacity * 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    const belugaX = 125.0; // Position X de la tête du beluga
    final belugaScreenY = belugaY * size.height; // Position Y réelle du beluga

    // Dessine des ondes concentriques
    for (int i = 1; i <= 5; i++) {
      final radius = i * 30.0 * echolocationProgress;
      canvas.drawCircle(
        Offset(belugaX, belugaScreenY),
        radius,
        wavePaint..color = DarkModeColors.echoBlue.withValues(
          alpha: opacity * 0.6 * (1.0 - echolocationProgress),
        ),
      );
    }

    // Dessine des particules d'écho
    final random = Random(42); // Seed fixe pour des particules consistantes
    for (int i = 0; i < 20; i++) {
      final angle = (i * 18.0) * (pi / 180.0); // 20 particules réparties
      final distance = 100.0 + (50.0 * echolocationProgress);
      final x = belugaX + cos(angle) * distance;
      final y = belugaScreenY + sin(angle) * distance * 0.6; // Légèrement aplati

      if (x >= 0 && x <= size.width && y >= 0 && y <= size.height) {
        final particlePaint = Paint()
          ..color = DarkModeColors.echoBlue.withValues(
            alpha: opacity * 0.8 * (1.0 - echolocationProgress),
          )
          ..style = PaintingStyle.fill;

        canvas.drawCircle(Offset(x, y), 2, particlePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant TerrainPainter oldDelegate) {
    return oldDelegate.isEchoActive != isEchoActive ||
           oldDelegate.echolocationProgress != echolocationProgress ||
           oldDelegate.pulseIntensity != pulseIntensity ||
           oldDelegate.belugaY != belugaY ||
           oldDelegate.terrain.length != terrain.length;
  }
}