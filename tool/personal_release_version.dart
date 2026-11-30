import 'dart:io';

import 'package:baocode/update/version.dart';

/// Calculates and writes the deterministic personal-channel version.
///
/// The build is the upstream release build plus one, plus the number of
/// personal commits after that release commit. The patch history must be
/// linear and every personal commit must be based on the supplied tag.
Future<void> main(List<String> arguments) async {
  if (arguments.length != 3) {
    _fail(
      'Usage: dart run tool/personal_release_version.dart '
      '<upstream-version> <patch-base-version> <patch-commit-count>',
    );
  }
  final upstream = AppVersion.tryParse(arguments[0]);
  final patchBase = AppVersion.tryParse(arguments[1]);
  final patchCommitCount = int.tryParse(arguments[2]);
  if (upstream == null || upstream.build == 0) {
    _fail('The upstream release must include a numeric build number.');
  }
  if (patchBase == null || patchBase.build == 0) {
    _fail('The personal patch base must include a numeric build number.');
  }
  if (patchCommitCount == null || patchCommitCount < 0) {
    _fail('The personal commit count must be a non-negative integer.');
  }
  final next = AppVersion(
    upstream.major,
    upstream.minor,
    upstream.patch,
    preRelease: upstream.preRelease,
    build: (upstream.build > patchBase.build ? upstream.build : patchBase.build) +
        1 +
        patchCommitCount,
  );
  if (next <= upstream) _fail('The personal version must exceed upstream.');

  final root = File.fromUri(Platform.script).parent.parent.absolute;
  final pubspec = File('${root.path}/pubspec.yaml');
  final source = File('${root.path}/lib/update/version.dart');
  final pubspecText = pubspec.readAsStringSync();
  final sourceText = source.readAsStringSync();
  final pubspecVersion = RegExp(r'^version:\s*(\S+)', multiLine: true);
  final sourceVersion = RegExp(
    r"^const appVersionString = '(\S+)';",
    multiLine: true,
  );
  final pubspecMatch = pubspecVersion.firstMatch(pubspecText);
  final sourceMatch = sourceVersion.firstMatch(sourceText);
  if (pubspecMatch == null || sourceMatch == null) {
    _fail('Could not locate both version declarations.');
  }
  final currentPubspecVersion = AppVersion.parse(pubspecMatch.group(1)!);
  final currentSourceVersion = AppVersion.parse(sourceMatch.group(1)!);
  if (currentPubspecVersion != currentSourceVersion) {
    _fail('pubspec.yaml and lib/update/version.dart versions differ.');
  }
  final updatedPubspec = pubspecText.replaceFirst(
    pubspecVersion,
    'version: $next',
  );
  final updatedSource = sourceText.replaceFirst(
    sourceVersion,
    "const appVersionString = '$next';",
  );
  source.writeAsStringSync(updatedSource);
  pubspec.writeAsStringSync(updatedPubspec);
  stdout.writeln(next);
}

Never _fail(String message) {
  stderr.writeln(message);
  exit(1);
}
