import 'package:flutter/material.dart';
import 'package:belugatrial/theme.dart';

class PauseWidget extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onQuit;

  const PauseWidget({
    super.key,
    required this.onResume,
    required this.onRestart,
    required this.onQuit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.8),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: DarkModeColors.oceanDeep,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: DarkModeColors.echoBlue,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: DarkModeColors.echoBlue.withValues(alpha: 0.3),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icône de pause
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: DarkModeColors.echoBlue.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: const Icon(
                  Icons.pause_circle_filled,
                  color: DarkModeColors.echoBlue,
                  size: 48,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Titre
              Text(
                'JEU EN PAUSE',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: DarkModeColors.belugaWhite,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Boutons
              Column(
                children: [
                  // Bouton Reprendre
                  SizedBox(
                    width: 200,
                    child: ElevatedButton.icon(
                      onPressed: onResume,
                      icon: const Icon(Icons.play_arrow, color: DarkModeColors.oceanDeep),
                      label: const Text(
                        'REPRENDRE',
                        style: TextStyle(
                          color: DarkModeColors.oceanDeep,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: DarkModeColors.echoBlue,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Bouton Recommencer
                  SizedBox(
                    width: 200,
                    child: ElevatedButton.icon(
                      onPressed: onRestart,
                      icon: const Icon(Icons.refresh, color: DarkModeColors.oceanDeep),
                      label: const Text(
                        'RECOMMENCER',
                        style: TextStyle(
                          color: DarkModeColors.oceanDeep,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: DarkModeColors.belugaWhite,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Bouton Quitter
                  SizedBox(
                    width: 200,
                    child: ElevatedButton.icon(
                      onPressed: onQuit,
                      icon: const Icon(Icons.exit_to_app, color: DarkModeColors.belugaWhite),
                      label: const Text(
                        'QUITTER',
                        style: TextStyle(
                          color: DarkModeColors.belugaWhite,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.withValues(alpha: 0.8),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Instructions
              Text(
                'Appuyez sur P pour reprendre',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: DarkModeColors.echoBlue,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
