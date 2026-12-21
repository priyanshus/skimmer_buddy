import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/category_store.dart';
import '../data/raw_input_store.dart';

String _cell(String? v) {
  final s = v ?? '';
  return s.contains(RegExp(r'[",\n\r]')) ? '"${s.replaceAll('"', '""')}"' : s;
}

/// RFC 4180 CSV of [quotes], one row each, category by name.
String quotesToCsv(List<RawInput> quotes, List<Category> categories) {
  final names = {for (final c in categories) c.id: c.name};
  final rows = [
    ['Quote', 'Category', 'Source', 'App', 'Note', 'Captured'],
    for (final q in quotes)
      [
        q.text,
        names[q.categoryId] ?? 'Uncategorized',
        q.source,
        q.app,
        q.whyNote,
        q.createdAt.toIso8601String(),
      ],
  ];
  return rows.map((r) => r.map(_cell).join(',')).join('\r\n');
}

/// Writes the CSV to the Downloads folder and returns the file path.
Future<String> exportQuotesCsv(
  List<RawInput> quotes,
  List<Category> categories,
) async {
  final dir = await getDownloadsDirectory() ?? Directory.systemTemp;
  final stamp = DateTime.now().toIso8601String().substring(0, 10);
  final file = File(p.join(dir.path, 'skimmer-library-$stamp.csv'));
  // BOM so Excel reads UTF-8 (curly quotes, accents) correctly.
  await file.writeAsString('\uFEFF${quotesToCsv(quotes, categories)}');
  return file.path;
}
