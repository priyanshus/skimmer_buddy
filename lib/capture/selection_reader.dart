/// Reads the text currently selected in the frontmost app by pressing copy
/// and reading the clipboard, then puts the old clipboard back.
///
/// The clipboard is cleared first, so "still empty" reliably means "nothing
/// was selected" (even if the selection equals the old clipboard text).
class SelectionReader {
  SelectionReader({
    required this.getClipboard,
    required this.setClipboard,
    required this.sendCopy,
    this.pollEvery = const Duration(milliseconds: 50),
    this.maxPolls = 10,
  });

  final Future<String?> Function() getClipboard;
  final Future<void> Function(String) setClipboard;
  final Future<void> Function() sendCopy;
  final Duration pollEvery;
  final int maxPolls;

  /// Returns the selected text, or null if nothing is selected.
  Future<String?> read() async {
    final previous = await getClipboard();
    await setClipboard('');
    try {
      await sendCopy();
      // Slow apps fill the clipboard late, so poll instead of one fixed wait.
      for (var i = 0; i < maxPolls; i++) {
        await Future<void>.delayed(pollEvery);
        final text = (await getClipboard())?.trim() ?? '';
        if (text.isNotEmpty) return text;
      }
      return null;
    } finally {
      // ponytail: text only; an image on the clipboard is not restored.
      await setClipboard(previous ?? '');
    }
  }
}
