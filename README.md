<div align="center">

<img src="assets/logo/skimmer_mark.svg" alt="Skimmer Buddy logo" width="96" />

# Skimmer Buddy

**Save any text with a hotkey. Find it later by keyword or by meaning.**

[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](LICENSE)
![Platforms](https://img.shields.io/badge/platforms-macOS%20%7C%20Windows-lightgrey)

</div>

<table>
  <tr>
    <td width="33%"><b>1. Save</b><br />Select text in any app and press a hotkey.</td>
    <td width="33%"><b>2. Find by keyword</b><br />Exact words, optionally within one category.</td>
    <td width="33%"><b>3. Find by meaning</b><br />Search for an idea without remembering the words.</td>
  </tr>
</table>

<p align="center">
  <img src="public/demo.gif" alt="Search results" />
</p>

Runs on your machine, free, for macOS and Windows.

## Features

- **One-hotkey capture** of the current selection from any app, or paste from the tray menu.
- **Auto-categorising.** A model you choose picks a category for each quote. Default categories: AI, Programming, Software Design, Best Practices, Product, Leadership, Business, Philosophy, Productivity, Writing. Add, rename or remove them in Settings.[Coming Soon]
- **Keyword search**, optionally limited to one category.
- **Search by meaning** for ideas you can't phrase. Shows the best 5 matches, with "Show more" for the rest.
- **Library** to browse, copy (with source and date attribution), delete and export quotes to CSV.
- **Tray app** with an update check and customisable global hotkeys.

Out of scope for v1: browser extension, voice capture, iPhone, sync.

## Default hotkeys

| Action | macOS | Windows |
| --- | --- | --- |
| Capture selection | ⌃ ⌥ S | Ctrl + Alt + S |
| Search | ⌃ ⌥ F | Ctrl + Alt + F |
| Open library | ⌃ ⌥ L | Ctrl + Alt + L |

Change them in Settings → Hotkeys.

## Setup

1. Install it:
   - **macOS (Homebrew):** `brew install --cask priyanshus/skimmer/skimmer-buddy`
   - **Or download** the latest build from the [Releases](https://github.com/priyanshus/skimmer_buddy/releases) page (`.dmg` for macOS, `.zip` for Windows).
2. On macOS, grant Accessibility permission when asked. Capture needs it to read your selection.

The embedding model for meaning search is downloaded on first use, then runs in-process.

## How it works

```
hotkey → read selection → save (SQLite) → categorise (Decision LLM) → embed (EmbeddingGemma) → vector index (ObjectBox HNSW)
```

The quote is saved first, so a slow or failed model call never loses it. Quotes missing a vector are re-indexed on the next launch. See [docs/architecture.md](docs/architecture.md) and [docs/db_schema.md](docs/db_schema.md) for more.

<details>
<summary><h2>Development</h2></summary>

Requires [Flutter](https://docs.flutter.dev/get-started/install) (Dart `^3.14`).

```sh
flutter pub get
flutter run -d macos     # or: -d windows
flutter analyze
flutter test
```

After changing the ObjectBox model (`lib/search/quote_vector.dart`), regenerate code:

```sh
dart run build_runner build
```

Enable the secret-scanning pre-commit hook once per clone (needs [gitleaks](https://github.com/gitleaks/gitleaks)):

```sh
git config core.hooksPath .githooks
```

Releases are tag-driven. See [docs/RELEASE_CHECKLIST.md](docs/RELEASE_CHECKLIST.md).

### Project layout

| Path | Contents |
| --- | --- |
| `lib/capture/` | Hotkey, selection reader, capture popup |
| `lib/llm/` | Decision LLM client and config (coming soon) |
| `lib/search/` | Keyword and semantic search, vector store, results UI |
| `lib/data/` | SQLite stores and migrations |
| `lib/settings/`, `lib/tray/`, `lib/onboarding/` | Settings, tray menu, first-run flow |
| `lib/core/` | Shared widgets, hotkey registry |

</details>

## License

[MITNC-1.0](LICENSE): MIT-style terms for everyone except Anthropic, PBC and its affiliates, products and pipelines, which are granted no rights. This is a source-available license, not OSI open source. See the [license repo](https://github.com/the-shop/mitnc).
