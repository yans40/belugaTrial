import 'package:flutter/material.dart';
import 'package:belugatrial/theme.dart';
import 'package:belugatrial/game_models.dart';
import 'dart:math';

class SerpentinePathWidget extends StatefulWidget {
  final List<PathPoint> pathPoints;
  final bool isEchoActive;
  final double echolocationProgress;

  const SerpentinePathWidget({
    super.key,
    required this.pathPoints,
    required this.isEchoActive,
    required this.echolocationProgress,
  });

  @override
  State<SerpentinePathWidget> createState() => _SerpentinePathWidgetState();
}

class _SerpentinePathWidgetState extends State<SerpentinePathWidget>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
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
          painter: SerpentinePathPainter(
            pathPoints: widget.pathPoints,
            isEchoActive: widget.isEchoActive,
            echolocationProgress: widget.echolocationProgress,
            pulseIntensity: _pulseAnimation.value,
          ),
          size: MediaQuery.of(context).size,
        );
      },
    );
  }
}

class SerpentinePathPainter extends CustomPainter {
  final List<PathPoint> pathPoints;
  final bool isEchoActive;
  final double echolocationProgress;
  final double pulseIntensity;

  SerpentinePathPainter({
    required this.pathPoints,
    required this.isEchoActive,
    required this.echolocationProgress,
    required this.pulseIntensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (!isEchoActive || pathPoints.isEmpty) return;

    // Calcule l'opacité basée sur le progrès de l'écholocalisation
    final double baseOpacity = (1.0 - echolocationProgress).clamp(0.0, 1.0);

    // Paint pour les bords du chemin
    final pathPaint = Paint()
      ..color = DarkModeColors.echoBlue.withValues(alpha: baseOpacity * 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    // Paint pour l'intérieur du chemin
    final fillPaint = Paint()
      ..color = DarkModeColors.echoBlue.withValues(alpha: baseOpacity * 0.1)
      ..style = PaintingStyle.fill;

    // Paint pour l'effet de pulsation
    final pulsePaint = Paint()
      ..color = DarkModeColors.echoBlue.withValues(alpha: baseOpacity * 0.2 * pulseIntensity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Dessine le chemin serpentant
    _drawSerpentinePath(canvas, size, pathPaint, fillPaint, pulsePaint, baseOpacity);
  }

  void _drawSerpentinePath(Canvas canvas, Size size, Paint pathPaint, Paint fillPaint, Paint pulsePaint, double opacity) {
    if (pathPoints.length < 2) return;

    // Crée le chemin principal
    final path = Path();
    final topPath = Path();
    final bottomPath = Path();

    // Point de départ
    final firstPoint = pathPoints.first;
    final topY = firstPoint.y - firstPoint.width / 2;
    final bottomY = firstPoint.y + firstPoint.width / 2;

    path.moveTo(firstPoint.x, topY);
    topPath.moveTo(firstPoint.x, topY);
    bottomPath.moveTo(firstPoint.x, bottomY);

    // Dessine les courbes du chemin
    for (int i = 1; i < pathPoints.length; i++) {
      final currentPoint = pathPoints[i];
      final prevPoint = pathPoints[i - 1];

      // Calcule les points de contrôle pour une courbe fluide
      final controlPoint1X = prevPoint.x + (currentPoint.x - prevPoint.x) * 0.5;
      final controlPoint2X = prevPoint.x + (currentPoint.x - prevPoint.x) * 0.5;

      // Points du haut
      final currentTopY = currentPoint.y - currentPoint.width / 2;
      final prevTopY = prevPoint.y - prevPoint.width / 2;

      // Points du bas
      final currentBottomY = currentPoint.y + currentPoint.width / 2;
      final prevBottomY = prevPoint.y + prevPoint.width / 2;

      // Dessine les courbes
      topPath.quadraticBezierTo(
        controlPoint1X, prevTopY,
        currentPoint.x, currentTopY,
      );

      bottomPath.quadraticBezierTo(
        controlPoint2X, prevBottomY,
        currentPoint.x, currentBottomY,
      );
    }

    // Ferme le chemin pour créer une forme fermée
    path.addPath(topPath, Offset.zero);
    path.lineTo(pathPoints.last.x, pathPoints.last.y + pathPoints.last.width / 2);
    path.addPath(bottomPath, Offset.zero);
    path.close();

    // Dessine l'effet de pulsation en premier
    canvas.drawPath(path, pulsePaint);

    // Dessine le remplissage
    canvas.drawPath(path, fillPaint);

    // Dessine les bords
    canvas.drawPath(path, pathPaint);

    // Dessine des lignes de guidage pour le beluga
    _drawGuidanceLines(canvas, size, opacity);
  }

  void _drawGuidanceLines(Canvas canvas, Size size, double opacity) {
    final guidancePaint = Paint()
      ..color = DarkModeColors.echoBlue.withValues(alpha: opacity * 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Dessine des lignes verticales pour guider le beluga
    for (int i = 0; i < pathPoints.length; i += 3) {
      final point = pathPoints[i];
      if (point.x >= 0 && point.x <= size.width) {
        canvas.drawLine(
          Offset(point.x, point.y - point.width / 2),
          Offset(point.x, point.y + point.width / 2),
          guidancePaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant SerpentinePathPainter oldDelegate) {
    return oldDelegate.isEchoActive != isEchoActive ||
           oldDelegate.echolocationProgress != echolocationProgress ||
           oldDelegate.pulseIntensity != pulseIntensity ||
           oldDelegate.pathPoints.length != pathPoints.length;
  }
}
