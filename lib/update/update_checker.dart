import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

import 'update_installer.dart';

/// A newer release found on GitHub.
class UpdateInfo {
  const UpdateInfo({
    required this.version,
    required this.url,
    this.assetUrl,
    this.notes = '',
  });

  final String version;
  final String url;
  final String? assetUrl; // installer for this OS; null = open [url] instead
  final String notes; // release notes (markdown shown as plain text)
}

/// Asks GitHub for the latest release and publishes it on [available] when it
/// is newer than the running app. Never throws: a failed check is silent.
class UpdateChecker {
  UpdateChecker({
    required this.currentVersion,
    required this.latestReleaseApi,
    http.Client? client,
  }) : _http = client ?? http.Client();

  /// e.g. https://api.github.com/repos/priyanshus/skimmer_buddy/releases/latest
  /// ponytail: placeholder until the real release URL is provided.
  static const defaultApi =
      'https://api.github.com/repos/priyanshus/skimmer_buddy/releases/latest';

  final String currentVersion;
  final String latestReleaseApi;
  final http.Client _http;
  final available = ValueNotifier<UpdateInfo?>(null);

  Future<void> check() async {
    try {
      final res = await _http
          .get(Uri.parse(latestReleaseApi))
          .timeout(const Duration(seconds: 5));
      if (res.statusCode != 200) return;
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final tag = (json['tag_name'] as String).replaceFirst(RegExp('^v'), '');
      if (isNewer(tag, currentVersion)) {
        available.value = UpdateInfo(
          version: tag,
          url: json['html_url'] as String,
          assetUrl: _assetFor(json['assets']),
          notes: (json['body'] as String? ?? '').trim(),
        );
      }
    } catch (e) {
      debugPrint('[update] check failed: $e');
    }
  }

  static String? _assetFor(Object? assets) {
    for (final a in (assets as List? ?? const [])) {
      final url = a['browser_download_url'] as String;
      if (url.endsWith(UpdateInstaller.assetSuffix)) return url;
    }
    return null;
  }

  var _promptedThisRun = false;

  /// Checks, then says whether to pop the update window: only once per run,
  /// and never for a version the user chose to skip.
  Future<bool> checkAndShouldPrompt() async {
    await check();
    final info = available.value;
    if (info == null || _promptedThisRun) return false;
    _promptedThisRun = true;
    return info.version != await _skipped();
  }

  Future<File> _skipFile() async => File(
    p.join((await getApplicationSupportDirectory()).path, 'skipped_version'),
  );

  Future<String?> _skipped() async {
    final f = await _skipFile();
    return await f.exists() ? (await f.readAsString()).trim() : null;
  }

  Future<void> skip(String version) async =>
      (await _skipFile()).writeAsString(version);

  /// Opens the release page in the default browser.
  static Future<void> open(String url) => Process.run(
    Platform.isMacOS ? 'open' : 'cmd',
    Platform.isMacOS ? [url] : ['/c', 'start', '', url],
  );

  /// Compares versions like "1.10.0" or "1.0.0-beta-2"; ignores "+build".
  /// A final release beats any pre-release of the same number.
  @visibleForTesting
  static bool isNewer(String latest, String current) {
    (List<int>, String?) parse(String v) {
      final noBuild = v.split('+').first;
      final dash = noBuild.indexOf('-');
      final core = dash < 0 ? noBuild : noBuild.substring(0, dash);
      return (
        core.split('.').map((p) => int.tryParse(p) ?? 0).toList(),
        dash < 0 ? null : noBuild.substring(dash + 1),
      );
    }

    final (a, preA) = parse(latest);
    final (b, preB) = parse(current);
    for (var i = 0; i < 3; i++) {
      final x = i < a.length ? a[i] : 0, y = i < b.length ? b[i] : 0;
      if (x != y) return x > y;
    }
    if (preA == preB) return false;
    if (preA == null) return true; // final > pre-release
    if (preB == null) return false;
    // ponytail: compares the trailing number ("beta-2" vs "beta-10") only.
    int n(String s) => int.tryParse(RegExp(r'\d+$').stringMatch(s) ?? '') ?? 0;
    return n(preA) > n(preB);
  }
}
