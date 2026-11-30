import 'package:flutter_test/flutter_test.dart';
import 'package:baocode/update/version.dart';

AppVersion personalVersion(String upstream, int commits) {
  final base = AppVersion.parse(upstream);
  return AppVersion(
    base.major,
    base.minor,
    base.patch,
    preRelease: base.preRelease,
    build: base.build + commits + 1,
  );
}

void main() {
  test('personal build number is deterministic and above upstream', () {
    final upstream = AppVersion.parse('2.0.11+44');
    final firstRun = personalVersion('$upstream', 2);
    final repeatedRun = personalVersion('$upstream', 2);
    final laterPatch = personalVersion('$upstream', 3);

    expect(firstRun, AppVersion.parse('2.0.11+47'));
    expect(repeatedRun, firstRun);
    expect(firstRun, greaterThan(upstream));
    expect(laterPatch, greaterThan(firstRun));
  });
}
