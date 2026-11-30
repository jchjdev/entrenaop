import 'dart:convert';
import 'dart:io';

import 'package:entrenaop/features/physical_assessment/domain/catalogs/fas_periodic_2027_reference.dart';

Future<void> main() async {
  final rawReference = await File(FasPeriodic2027Reference.assetPath)
      .readAsString();
  final reference = jsonDecode(rawReference) as Map<String, dynamic>;
  FasPeriodic2027Reference.fromJson(reference);

  final build = await Directory('build').absolute.create();
  final temp = await build.createTemp('website-tgcf-');
  try {
    final runtime = File('${temp.path}/tgcf-engine.js');
    final compile = await Process.run(Platform.resolvedExecutable, [
      'compile',
      'js',
      '-O2',
      '--no-source-maps',
      '-o',
      runtime.path,
      'tools/website_tgcf.dart',
    ], workingDirectory: Directory.current.path);
    if (compile.exitCode != 0) {
      stderr.write(compile.stdout);
      stderr.write(compile.stderr);
      exitCode = compile.exitCode;
      return;
    }

    final output = File('website/next/tgcf-engine.js');
    await output.writeAsString(
      '// Generado con dart tools/build_website_tgcf.dart\n'
      '${await runtime.readAsString()}\n'
      'globalThis.entrenaopTgcf = createEntrenaopTgcf(${jsonEncode(jsonEncode(reference))});\n',
    );
    stdout.writeln('Generado ${output.path} (${await output.length()} bytes)');
  } finally {
    await for (final entry in temp.list()) {
      await entry.delete();
    }
    await temp.delete();
  }
}
