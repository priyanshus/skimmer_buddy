import 'package:flutter_test/flutter_test.dart';
import 'package:skimmer_buddy/update/update_checker.dart';

void main() {
  test('isNewer compares numerically', () {
    expect(UpdateChecker.isNewer('1.10.0', '1.9.2'), isTrue);
    expect(UpdateChecker.isNewer('1.0.0', '1.0.0'), isFalse);
    expect(UpdateChecker.isNewer('0.9.9', '1.0.0+3'), isFalse);
  });

  test('final release beats beta, newer beta beats older', () {
    expect(UpdateChecker.isNewer('1.0.0', '1.0.0-beta-0'), isTrue);
    expect(UpdateChecker.isNewer('1.0.0-beta-1', '1.0.0-beta-0'), isTrue);
    expect(UpdateChecker.isNewer('1.0.0-beta-0', '1.0.0'), isFalse);
  });
}
