import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

/// Downloads the release asset for this OS, starts a helper that replaces the
/// running app once it exits, and relaunches it. The caller must quit the app
/// right after [install] returns. Throws on any failure so the caller can fall
/// back to opening the release page.
class UpdateInstaller {
  /// Asset name suffix the release workflows publish for each OS.
  static String get assetSuffix =>
      Platform.isMacOS ? '-macos.dmg' : '-windows-setup.exe';

  /// [onProgress] gets 0..1 while downloading (1 = done, now installing).
  Future<void> install(
    String assetUrl, {
    void Function(double)? onProgress,
  }) async {
    final dir = await Directory.systemTemp.createTemp('skimmer_update_');
    final file = File(p.join(dir.path, p.basename(Uri.parse(assetUrl).path)));
    final res = await http.Client().send(
      http.Request('GET', Uri.parse(assetUrl)),
    );
    if (res.statusCode != 200) {
      throw HttpException('download ${res.statusCode}');
    }
    final total = res.contentLength ?? 0;
    var got = 0;
    await res.stream
        .map((chunk) {
          got += chunk.length;
          if (total > 0) onProgress?.call(got / total);
          return chunk;
        })
        .pipe(file.openWrite());
    onProgress?.call(1);

    if (Platform.isMacOS) {
      await _installMac(file, dir);
    } else {
      await _installWindows(file);
    }
  }

  Future<void> _installWindows(File setup) => Process.start(setup.path, [
    '/VERYSILENT',
    '/SUPPRESSMSGBOXES',
    '/CLOSEAPPLICATIONS',
  ], mode: ProcessStartMode.detached);

  Future<void> _installMac(File dmg, Directory tmp) async {
    // .../SkimmerBuddy.app/Contents/MacOS/<exe> -> .../SkimmerBuddy.app
    final dest = p.dirname(p.dirname(p.dirname(Platform.resolvedExecutable)));
    final mount = p.join(tmp.path, 'mnt');
    final attach = await Process.run('hdiutil', [
      'attach', '-nobrowse', '-readonly', '-mountpoint', mount, dmg.path, //
    ]);
    if (attach.exitCode != 0) throw ProcessException('hdiutil', [dmg.path]);

    // Waits for this process to exit, swaps the bundle, detaches, relaunches.
    // Positional args avoid any quoting problems with spaces in paths.
    const script = r'''
while kill -0 "$1" 2>/dev/null; do sleep 0.2; done
ditto "$2/SkimmerBuddy.app" "$3.new" && rm -rf "$3" && mv "$3.new" "$3"
hdiutil detach "$2" -quiet
open "$3"
''';
    await Process.start('/bin/sh', [
      '-c', script, 'sh', '$pid', mount, dest, //
    ], mode: ProcessStartMode.detached);
  }
}
