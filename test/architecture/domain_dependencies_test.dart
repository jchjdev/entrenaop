@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dominio y aplicación respetan las dependencias entre capas', () {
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
        final application = relative.contains('/application/');
        if (!domain && !application) continue;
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

  test('las pantallas no importan directamente Supabase ni adaptadores', () {
    final violations = <String>[];
    final imports = RegExp(
      r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
      multiLine: true,
    );
    final trainerScreen = RegExp(r'_(page|dialog|screen|widget|editor)\.dart$');
    for (final root in ['lib', 'admin_app/lib', 'trainer_app/lib']) {
      for (final file in Directory(
        root,
      ).listSync(recursive: true).whereType<File>()) {
        final path = file.path.replaceAll('\\', '/');
        if (!path.endsWith('.dart')) continue;
        if (!path.contains('/presentation/') &&
            !(root == 'trainer_app/lib' && trainerScreen.hasMatch(path))) {
          continue;
        }
        for (final match in imports.allMatches(file.readAsStringSync())) {
          final dependency = match.group(1)!;
          if (RegExp(r'^package:(supabase_flutter|supabase|postgrest|gotrue)/')
                  .hasMatch(dependency) ||
              dependency.split('/').contains('data')) {
            violations.add('$path → $dependency');
          }
        }
      }
    }
    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('el dominio no llega indirectamente a Flutter ni Supabase', () {
    final packages = {
      'entrenaop': Directory('lib'),
      'entrenaop_admin': Directory('admin_app/lib'),
      'entrenaop_trainer': Directory('trainer_app/lib'),
      for (final directory in Directory(
        'packages',
      ).listSync().whereType<Directory>())
        directory.path.replaceAll('\\', '/').split('/').last: Directory(
          '${directory.path}/lib',
        ),
    };
    final imports = RegExp(
      r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
      multiLine: true,
    );
    final violations = <String>[];
    final visited = <String>{};

    void inspect(File file) {
      final path = file.absolute.uri.normalizePath().toFilePath();
      if (!visited.add(path)) return;
      for (final match in imports.allMatches(file.readAsStringSync())) {
        final dependency = match.group(1)!;
        if (_isInfrastructure(dependency) ||
            dependency.startsWith('package:video_player/') ||
            dependency
                .split('/')
                .any((part) => part == 'data' || part == 'presentation')) {
          violations.add('${file.path} → $dependency');
          continue;
        }
        final uri = Uri.parse(dependency);
        final File? target;
        if (uri.scheme == 'package') {
          final segments = uri.pathSegments;
          final directory = packages[segments.first];
          target = directory == null
              ? null
              : File('${directory.path}/${segments.skip(1).join('/')}');
        } else if (uri.scheme.isEmpty) {
          target = File.fromUri(file.absolute.uri.resolveUri(uri));
        } else {
          target = null;
        }
        if (target != null && target.existsSync()) inspect(target);
      }
    }

    for (final entry in packages.entries) {
      for (final file
          in entry.value.listSync(recursive: true).whereType<File>()) {
        final path = file.path.replaceAll('\\', '/');
        if (!path.endsWith('.dart')) continue;
        if (path.contains('/domain/') ||
            path.endsWith('/domain.dart') ||
            {'workout_core', 'device_activity_core'}.contains(entry.key)) {
          inspect(file);
        }
      }
    }
    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('las aplicaciones comparten paquetes, sin importar otras apps', () {
    final roots = {
      'lib': 'entrenaop',
      'admin_app/lib': 'entrenaop_admin',
      'trainer_app/lib': 'entrenaop_trainer',
      for (final directory in Directory(
        'packages',
      ).listSync().whereType<Directory>())
        '${directory.path}/lib': directory.path
            .replaceAll('\\', '/')
            .split('/')
            .last,
    };
    const apps = {'entrenaop', 'entrenaop_admin', 'entrenaop_trainer'};
    final imports = RegExp(
      r'''^\s*(?:import|export)\s+['"]package:([^/]+)/''',
      multiLine: true,
    );
    final violations = <String>[];
    for (final root in roots.entries) {
      for (final file in Directory(
        root.key,
      ).listSync(recursive: true).whereType<File>()) {
        if (!file.path.endsWith('.dart')) continue;
        for (final match in imports.allMatches(file.readAsStringSync())) {
          final dependency = match.group(1)!;
          if (apps.contains(dependency) && root.value != dependency) {
            violations.add('${file.path} → $dependency');
          }
        }
      }
    }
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
