@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el dominio no depende de la presentación ni de infraestructura', () {
    final packages = Directory('packages');
    final roots = [
      Directory('lib'),
      Directory('admin_app/lib'),
      Directory('trainer_app/lib'),
      for (final package in packages.listSync().whereType<Directory>())
        Directory('${package.path}/lib'),
    ];
    final imports = RegExp(
      r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
      multiLine: true,
    );
    const purePackages = {'workout_core', 'device_activity_core'};
    final violations = <String>[];
    var checked = 0;

    for (final root in roots.where((directory) => directory.existsSync())) {
      final path = root.path.replaceAll('\\', '/');
      final package = path.split('/').first == 'packages'
          ? path.split('/')[1]
          : null;
      for (final file in root.listSync(recursive: true).whereType<File>()) {
        final relative = file.path.replaceAll('\\', '/');
        if (!relative.endsWith('.dart')) continue;
        final domain =
            purePackages.contains(package) ||
            relative.contains('/domain/') ||
            relative.endsWith('/domain.dart');
        if (!domain) continue;
        checked++;
        for (final match in imports.allMatches(file.readAsStringSync())) {
          final dependency = match.group(1)!;
          if (_isInfrastructure(dependency) ||
              dependency
                  .split('/')
                  .any((part) => part == 'data' || part == 'presentation')) {
            violations.add('$relative → $dependency');
          }
        }
      }
    }

    expect(checked, greaterThan(0), reason: 'Se debe inspeccionar el dominio.');
    expect(violations, isEmpty, reason: violations.join('\n'));
  });
}

bool _isInfrastructure(String dependency) {
  if (dependency == 'dart:ui' || dependency == 'dart:io') return true;
  if (!dependency.startsWith('package:')) return false;
  final package = dependency.substring('package:'.length).split('/').first;
  const infrastructure = {
    'flutter',
    'supabase',
    'supabase_flutter',
    'postgrest',
    'gotrue',
    'get_it',
    'http',
    'dio',
    'sqflite',
    'shared_preferences',
    'purchases_flutter',
    'geolocator',
    'path_provider',
    'permission_handler',
  };
  return infrastructure.contains(package) ||
      package.startsWith('flutter_') ||
      package.startsWith('firebase_');
}
