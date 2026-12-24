import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'capture/capture_hotkey.dart';
import 'capture/capture_popup.dart';
import 'capture/copy_sender.dart';
import 'capture/selection_reader.dart';
import 'data/app_database.dart';
import 'core/hotkey_binding.dart';
import 'core/hotkey_registry.dart';
import 'data/category_store.dart';
import 'data/hotkey_store.dart';
import 'data/raw_input_store.dart';
import 'llm/llm_config.dart';
import 'onboarding/onboarding_gate.dart';
import 'onboarding/onboarding_view.dart';
import 'search/embedder.dart';
import 'search/library_view.dart';
import 'search/results_view.dart';
import 'search/search_box.dart';
import 'search/search_service.dart';
import 'search/semantic_search.dart';
import 'search/vector_store.dart';
import 'settings/settings_view.dart';
import 'tray/tray_controller.dart';
import 'tray/tray_menu.dart';
import 'update/update_checker.dart';
import 'update/update_installer.dart';
import 'update/update_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final tray = TrayController();
  await tray.init();
  final db = await AppDatabase.open();
  final store = RawInputStore(db);
  final categories = CategoryStore(db);
  await categories.load();
  final semantic = SemanticSearch(
    embedder: LiteRtEmbedder(),
    vectors: await VectorStore.open(),
    quotes: store,
  );
  // Model download/load happens in the background; startup never waits on it.
  unawaited(semantic.indexMissing());
  final search = SearchService(quotes: store, semantic: semantic);
  final count = ValueNotifier(await store.count());
  final copy = CopySender();
  final capture = CaptureHotkey(
    copy: copy,
    reader: SelectionReader(
      getClipboard: () async =>
          (await Clipboard.getData(Clipboard.kTextPlain))?.text,
      setClipboard: (t) => Clipboard.setData(ClipboardData(text: t)),
      sendCopy: copy.sendCopy,
    ),
    onCaptured: tray.showCapture,
  );
  final hotkeys = HotkeyRegistry(
    store: HotkeyStore(db),
    handlers: {
      HotkeyAction.capture: capture.onPressed,
      HotkeyAction.write: tray.showWrite,
      HotkeyAction.search: tray.showSearch,
      HotkeyAction.library: tray.showLibrary,
    },
  );
  await hotkeys.init();
  final info = await PackageInfo.fromPlatform();
  final updates = UpdateChecker(
    currentVersion: info.version,
    latestReleaseApi: UpdateChecker.defaultApi,
  );
  unawaited(updates.check()); // also re-checked after every save
  runApp(
    MainApp(
      tray: tray,
      store: store,
      quoteCount: count,
      llmConfigStore: LlmConfigStore(db),
      categoryStore: categories,
      search: search,
      results: ValueNotifier<SearchResults?>(null),
      onSaved: () async => count.value = await store.count(),
      updates: updates,
      version: info.version,
      copy: copy,
      hotkeys: hotkeys,
    ),
  );
  if (await OnboardingGate.needed(copy)) tray.showOnboarding();
}

class MainApp extends StatelessWidget {
  const MainApp({
    super.key,
    required this.version,
    required this.tray,
    required this.store,
    required this.quoteCount,
    required this.onSaved,
    required this.llmConfigStore,
    required this.categoryStore,
    required this.search,
    required this.results,
    required this.copy,
    required this.updates,
    required this.hotkeys,
  });

  final CopySender copy;
  final UpdateChecker updates;
  final HotkeyRegistry hotkeys;
  final TrayController tray;
  final RawInputStore store;
  final String version;
  final ValueListenable<int> quoteCount;
  final Future<void> Function() onSaved;
  final LlmConfigStore llmConfigStore;
  final CategoryStore categoryStore;
  final SearchService search;
  final ValueNotifier<SearchResults?> results;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Lexend'),
      home: Scaffold(
        backgroundColor: Colors.transparent,
        body: ValueListenableBuilder(
          valueListenable: tray.view,
          builder: (_, view, _) => switch (view) {
            TrayView.search => ValueListenableBuilder(
              valueListenable: categoryStore.categories,
              builder: (_, list, _) => SearchBox(
                categories: list,
                onSearch: (q) async {
                  results.value = await search.run(q);
                  tray.showResults();
                },
                onClose: tray.hide,
              ),
            ),
            TrayView.results => ValueListenableBuilder(
              valueListenable: categoryStore.categories,
              builder: (_, list, _) => ValueListenableBuilder(
                valueListenable: results,
                builder: (_, r, _) => r == null
                    ? const SizedBox.shrink()
                    : ResultsView(
                        results: r,
                        categories: list,
                        onChangeFilters: tray.showSearch,
                        onClose: tray.hide,
                      ),
              ),
            ),
            TrayView.library => ValueListenableBuilder(
              valueListenable: categoryStore.categories,
              builder: (_, list, _) => LibraryView(
                quotes: store,
                categories: list,
                onClose: tray.hide,
                onDelete: (q) async {
                  await search.semantic.deleteQuote(q.id);
                  await onSaved(); // refreshes the tray's quote count
                },
              ),
            ),
            TrayView.settings => SettingsView(
              llmStore: llmConfigStore,
              categoryStore: categoryStore,
              hotkeys: hotkeys,
              onClose: tray.hide,
            ),
            TrayView.capture => ValueListenableBuilder(
              valueListenable: tray.captured,
              builder: (_, text, _) => _capturePopup(text, 'hotkey'),
            ),
            TrayView.write => _capturePopup('', 'typed', editable: true),
            TrayView.onboarding => OnboardingView(
              copy: copy,
              onDone: () {
                OnboardingGate.markDone();
                tray.hide();
              },
            ),
            TrayView.update => ValueListenableBuilder(
              valueListenable: updates.available,
              builder: (_, info, _) => info == null
                  ? const SizedBox.shrink()
                  : UpdateView(
                      info: info,
                      currentVersion: version,
                      onInstall: (onProgress) async {
                        final asset = info.assetUrl;
                        try {
                          if (asset == null) throw StateError('no asset');
                          await UpdateInstaller().install(
                            asset,
                            onProgress: onProgress,
                          );
                          tray.quit(); // helper swaps the app and relaunches
                        } catch (e) {
                          debugPrint('[update] install failed: $e');
                          UpdateChecker.open(info.url); // manual fallback
                          tray.hide();
                        }
                      },
                      onLater: tray.hide,
                      onSkip: () {
                        updates.skip(info.version);
                        tray.hide();
                      },
                    ),
            ),
            TrayView.menu => _menu(tray),
          },
        ),
      ),
    );
  }

  Widget _capturePopup(String text, String source, {bool editable = false}) =>
      ValueListenableBuilder(
        valueListenable: categoryStore.categories,
        builder: (_, list, _) => CapturePopup(
          text: text,
          editable: editable,
          categories: list,
          onCancel: tray.hide,
          onSave: (c, text) async {
            final saved = await store.save(
              text,
              source: source,
              categoryId: c.id,
            );
            await onSaved();
            tray.hide();
            unawaited(_promptUpdate()); // after hide, or it would close
            if (saved != null) unawaited(search.semantic.index(saved));
          },
        ),
      );

  /// Checks after a save and, if a new version is out, shows the update popup.
  Future<void> _promptUpdate() async {
    if (await updates.checkAndShouldPrompt()) tray.showUpdate();
  }

  static String _motivation(int n) => switch (n) {
    0 => 'Save your first good read',
    1 => '1 good thing saved so far',
    _ => '$n good things saved so far',
  };

  Widget _menu(TrayController tray) {
    return ValueListenableBuilder(
      valueListenable: updates.available,
      builder: (_, update, _) => ValueListenableBuilder(
        valueListenable: quoteCount,
        builder: (_, count, _) => ValueListenableBuilder(
          valueListenable: hotkeys.bindings,
          builder: (_, keys, _) => TrayMenu(
            status: _motivation(count),
            footer: 'v$version',
            updateChip: update == null
                ? null
                : TrayMenuItem(
                    label: 'Update available: v${update.version}',
                    icon: Icons.system_update_alt,
                    onTap: tray.showUpdate,
                  ),
            groups: [
              [
                TrayMenuItem(
                  label: 'Paste from clipboard',
                  icon: Icons.content_paste_go_outlined,
                  shortcut: keys[HotkeyAction.capture]?.label(),
                  onTap: () async {
                    final text = (await Clipboard.getData(Clipboard.kTextPlain))
                        ?.text;
                    // Blank clipboard: nothing to confirm, so just close.
                    if (text == null || text.trim().isEmpty) return tray.hide();
                    tray.showCapture(text.trim());
                  },
                ),
                TrayMenuItem(
                  label: 'Write',
                  icon: Icons.edit_outlined,
                  shortcut: keys[HotkeyAction.write]?.label(),
                  onTap: tray.showWrite,
                ),
                TrayMenuItem(
                  label: 'Search',
                  icon: Icons.search,
                  shortcut: keys[HotkeyAction.search]?.label(),
                  onTap: tray.showSearch,
                ),
              ],
              [
                TrayMenuItem(
                  label: 'Open library',
                  icon: Icons.library_books_outlined,
                  shortcut: keys[HotkeyAction.library]?.label(),
                  onTap: tray.showLibrary,
                ),
                TrayMenuItem(
                  label: 'Settings',
                  icon: Icons.tune,
                  onTap: tray.showSettings,
                ),
                TrayMenuItem(
                  label: 'Help',
                  icon: Icons.help_outline,
                  onTap: tray.showOnboarding,
                ),
              ],
              [
                TrayMenuItem(
                  label: 'Quit Skimmer Buddy',
                  icon: Icons.power_settings_new,
                  onTap: tray.quit,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
