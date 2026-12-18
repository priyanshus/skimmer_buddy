import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../capture/copy_sender.dart';

/// Decides whether to show the setup guide at launch: first run, or macOS
/// still lacking the Accessibility permission.
class OnboardingGate {
  static Future<File> _marker() async =>
      File(p.join((await getApplicationSupportDirectory()).path, 'onboarded'));

  static Future<bool> needed(CopySender copy) async {
    if (!await copy.isAllowed()) return true;
    return !await (await _marker()).exists();
  }

  static Future<void> markDone() async => (await _marker()).writeAsString('1');
}
