import 'package:flutter_test/flutter_test.dart';
import 'package:skimmer_buddy/data/raw_input_store.dart';
import 'package:skimmer_buddy/search/csv_export.dart';

void main() {
  test('escapes quotes, commas and newlines', () {
    final t = DateTime.utc(2026, 1, 2);
    final q = RawInput(
      id: '1',
      createdAt: t,
      updatedAt: t,
      text: 'He said "hi", then\nleft',
    );
    final lines = quotesToCsv([q], []).split('\r\n');
    expect(lines.first, 'Quote,Category,Source,App,Note,Captured');
    expect(lines[1], startsWith('"He said ""hi"", then'));
    expect(quotesToCsv([q], []), contains(',Uncategorized,'));
  });
}
