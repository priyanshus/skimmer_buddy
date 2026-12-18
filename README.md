# Skimmer Buddy

A personal quote notebook for Mac and Windows. Press one hotkey on selected text, a local model files it under a category, and you find it later by category, keyword or meaning. It runs fully on your machine and costs nothing.

## Features

- One-hotkey capture of selected text
- Local model auto-categorises each quote (default categories: AI, Software Best Practices, AI Best Practices, QA, Philosophy; the list can change)
- Search by category plus exact keyword, or by meaning

Out of scope for v1: browser extension, voice capture, iPhone, sync.

## Run

Requires [Flutter](https://docs.flutter.dev/get-started/install).

```sh
flutter pub get
flutter run -d macos     # or: -d windows
flutter test
```

## License

[MIT](LICENSE)
