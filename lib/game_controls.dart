import 'package:flutter/material.dart';
import 'package:belugatrial/theme.dart';

class GameControls extends StatelessWidget {
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onEcholocation;
  final bool gameOver;

  const GameControls({
    super.key,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onEcholocation,
    required this.gameOver,
  });

  @override
  Widget build(BuildContext context) {
    if (gameOver) return const SizedBox.shrink();

    return Stack(
      children: [
        // Contrôles de déplacement (côté droit)
        Positioned(
          right: 20,
          top: 0,
          bottom: 0,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Bouton monter
              GestureDetector(
                onTapDown: (_) => onMoveUp(),
                onLongPressStart: (_) => onMoveUp(),
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: DarkModeColors.oceanMid.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: DarkModeColors.echoBlue.withValues(alpha: 0.6),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.keyboard_arrow_up,
                    color: DarkModeColors.belugaWhite,
                    size: 32,
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Bouton descendre
              GestureDetector(
                onTapDown: (_) => onMoveDown(),
                onLongPressStart: (_) => onMoveDown(),
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: DarkModeColors.oceanMid.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: DarkModeColors.echoBlue.withValues(alpha: 0.6),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.keyboard_arrow_down,
                    color: DarkModeColors.belugaWhite,
                    size: 32,
                  ),
                ),
              ),
            ],
          ),
        ),
        
        // Bouton d'écholocalisation (centre bas)
        Positioned(
          bottom: 40,
          left: 0,
          right: 0,
          child: Center(
            child: GestureDetector(
              onTap: onEcholocation,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: DarkModeColors.echoBlue.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(40),
                  border: Border.all(
                    color: DarkModeColors.belugaWhite,
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: DarkModeColors.echoBlue.withValues(alpha: 0.4),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.radar,
                      color: DarkModeColors.oceanDeep,
                      size: 32,
                    ),
                    Text(
                      'ECHO',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: DarkModeColors.oceanDeep,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        
        // Zones de contrôle tactile invisible (pour améliorer l'expérience)
        Positioned(
          top: 0,
          bottom: 0,
          right: 0,
          width: 120,
          child: Column(
            children: [
              // Zone tactile haut
              Expanded(
                child: GestureDetector(
                  onTap: onMoveUp,
                  onPanUpdate: (details) {
                    if (details.delta.dy < 0) {
                      onMoveUp();
                    }
                  },
                  child: Container(
                    color: Colors.transparent,
                  ),
                ),
              ),
              
              // Zone tactile bas
              Expanded(
                child: GestureDetector(
                  onTap: onMoveDown,
                  onPanUpdate: (details) {
                    if (details.delta.dy > 0) {
                      onMoveDown();
                    }
                  },
                  child: Container(
                    color: Colors.transparent,
                  ),
                ),
              ),
            ],
          ),
        ),
        
        // Zone tactile centrale pour l'écholocalisation
        Positioned(
          bottom: 0,
          height: 200,
          left: 0,
          right: 120, // Évite de chevaucher avec les contrôles de déplacement
          child: GestureDetector(
            onTap: onEcholocation,
            child: Container(
              color: Colors.transparent,
            ),
          ),
        ),
      ],
    );
  }
}