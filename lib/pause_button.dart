import 'package:flutter/material.dart';
import 'package:belugatrial/theme.dart';

class PauseButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isPaused;

  const PauseButton({
    super.key,
    required this.onPressed,
    required this.isPaused,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 20,
      right: 20,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: DarkModeColors.oceanDeep.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: DarkModeColors.echoBlue,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: DarkModeColors.echoBlue.withValues(alpha: 0.3),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Icon(
            isPaused ? Icons.play_arrow : Icons.pause,
            color: DarkModeColors.echoBlue,
            size: 24,
          ),
        ),
      ),
    );
  }
}
