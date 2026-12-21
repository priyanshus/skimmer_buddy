import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:skimmer_buddy/core/hotkey_binding.dart';
import 'package:skimmer_buddy/data/app_database.dart';
import 'package:skimmer_buddy/data/hotkey_store.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('label is platform aware', () {
    final b = HotkeyAction.capture.defaultBinding;
    expect(b.label(mac: true), '⌃ ⌥ S');
    expect(b.label(mac: false), 'Ctrl + Alt + S');
  });

  test('store returns only saved bindings and round-trips them', () async {
    final db = await AppDatabase.open(path: inMemoryDatabasePath);
    final store = HotkeyStore(db);
    expect(await store.load(), isEmpty);

    final b = HotkeyBinding(
      key: PhysicalKeyboardKey.keyK,
      modifiers: {HotKeyModifier.meta, HotKeyModifier.shift},
      keyLabel: 'K',
    );
    await store.save(HotkeyAction.search, b);
    final loaded = (await store.load())[HotkeyAction.search]!;
    expect(loaded.sameAs(b), isTrue);
    expect(loaded.keyLabel, 'K');
    expect(await store.load(), isNot(contains(HotkeyAction.capture)));
    await db.close();
  });
}
