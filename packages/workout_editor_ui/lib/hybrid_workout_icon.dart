import 'package:flutter/material.dart';

class HybridWorkoutIcon extends StatelessWidget {
  const HybridWorkoutIcon({super.key});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 24,
    child: Stack(
      children: const [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Icon(Icons.directions_run_rounded, size: 19),
        ),
        Align(
          alignment: AlignmentDirectional.bottomEnd,
          child: Icon(Icons.fitness_center_rounded, size: 10),
        ),
      ],
    ),
  );
}
