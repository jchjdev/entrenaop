import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:workout_editor_ui/hybrid_workout_icon.dart';

/// Cada modalidad usa el mismo creador compartido.
Future<String?> chooseSessionEditor(BuildContext context) =>
    showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '¿Qué sesión quieres crear?',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.fitness_center_rounded),
                title: const Text('Fuerza y acondicionamiento'),
                onTap: () => sheetContext.pop('/plan/library/new'),
              ),
              ListTile(
                leading: const Icon(Icons.directions_run_rounded),
                title: const Text('Carrera'),
                subtitle: const Text('Continua, series o pirámide por tramos'),
                onTap: () => sheetContext.pop('/plan/library/new-running'),
              ),
              ListTile(
                leading: const HybridWorkoutIcon(),
                title: const Text('Híbrido'),
                subtitle: const Text(
                  'Combina tramos de carrera y ejercicios de fuerza',
                ),
                onTap: () => sheetContext.pop('/plan/library/new-hybrid'),
              ),
            ],
          ),
        ),
      ),
    );
