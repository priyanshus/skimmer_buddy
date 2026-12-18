import 'package:flutter_test/flutter_test.dart';
import 'package:skimmer_buddy/capture/selection_reader.dart';

/// Fake clipboard + fake "copy" that fills the clipboard with [selection].
SelectionReader _reader(List<String?> clip, {String? selection}) =>
    SelectionReader(
      getClipboard: () async => clip[0],
      setClipboard: (t) async => clip[0] = t,
      sendCopy: () async {
        if (selection != null) clip[0] = selection;
      },
      pollEvery: Duration.zero,
      maxPolls: 3,
    );

void main() {
  test('returns the selection and restores the old clipboard', () async {
    final clip = <String?>['old'];
    expect(await _reader(clip, selection: ' quote ').read(), 'quote');
    expect(clip[0], 'old');
  });

  test('nothing selected returns null and keeps the clipboard', () async {
    final clip = <String?>['old'];
    expect(await _reader(clip).read(), isNull);
    expect(clip[0], 'old');
  });

  test('selection equal to the old clipboard still counts', () async {
    final clip = <String?>['same'];
    expect(await _reader(clip, selection: 'same').read(), 'same');
  });

  test('whitespace-only selection is treated as nothing', () async {
    expect(await _reader(<String?>['x'], selection: '  \n').read(), isNull);
  });
}
