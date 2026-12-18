import 'package:flutter/material.dart';

class WorkoutModalityIcon extends StatelessWidget {
  const WorkoutModalityIcon({
    required this.isRunning,
    required this.isHybrid,
    this.size = 24,
    this.color,
    super.key,
  });

  final bool isRunning;
  final bool isHybrid;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: isHybrid
        ? 'Sesión híbrida'
        : isRunning
        ? 'Carrera'
        : 'Fuerza',
    excludeSemantics: true,
    child: isHybrid
        ? Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.directions_run_rounded,
                size: size * .72,
                color: color,
              ),
              const SizedBox(width: 2),
              Icon(
                Icons.fitness_center_rounded,
                size: size * .72,
                color: color,
              ),
            ],
          )
        : Icon(
            isRunning
                ? Icons.directions_run_rounded
                : Icons.fitness_center_rounded,
            size: size,
            color: color,
          ),
  );
}
