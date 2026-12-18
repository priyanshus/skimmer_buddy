import 'package:material_ui/material_ui.dart';

import '../core/brand_colors.dart';
import '../llm/llm_client.dart';
import '../llm/llm_config.dart';
import 'settings_widgets.dart';

/// Decision LLM connection form.
class LlmSettingsPanel extends StatefulWidget {
  const LlmSettingsPanel({
    super.key,
    required this.store,
    required this.onClose,
  });

  final LlmConfigStore store;
  final VoidCallback onClose;

  @override
  State<LlmSettingsPanel> createState() => _LlmSettingsPanelState();
}

class _LlmSettingsPanelState extends State<LlmSettingsPanel> {
  final _baseUrl = TextEditingController();
  final _apiKey = TextEditingController();
  final _model = TextEditingController();
  String? _message;
  var _isError = false;
  var _testing = false;

  @override
  void initState() {
    super.initState();
    widget.store.loadDecision().then((c) {
      if (c == null || !mounted) return;
      _baseUrl.text = c.baseUrl;
      _apiKey.text = c.apiKey;
      _model.text = c.model;
    });
  }

  @override
  void dispose() {
    _baseUrl.dispose();
    _apiKey.dispose();
    _model.dispose();
    super.dispose();
  }

  void _clearMessage() => setState(() => _message = null);

  /// Validated form values, or null (and an error shown) if invalid.
  LlmConfig? _readConfig() {
    final url = Uri.tryParse(_baseUrl.text.trim());
    final urlOk =
        url != null && url.hasAuthority && url.scheme.startsWith('http');
    if (!urlOk) {
      setState(() => _message = 'Enter a valid http(s) base URL');
    } else if (_apiKey.text.trim().isEmpty || _model.text.trim().isEmpty) {
      setState(() => _message = 'API key and model name are required');
    } else {
      return LlmConfig(
        baseUrl: _baseUrl.text.trim(),
        apiKey: _apiKey.text.trim(),
        model: _model.text.trim(),
      );
    }
    _isError = true;
    return null;
  }

  Future<void> _save() async {
    final config = _readConfig();
    if (config == null) return;
    await widget.store.saveDecision(config);
    widget.onClose();
  }

  Future<void> _test() async {
    final config = _readConfig();
    if (config == null) return;
    setState(() {
      _testing = true;
      _message = null;
    });
    try {
      await LlmClient(config)
          .chat(system: 'Reply with the single word OK.', user: 'ping');
      _isError = false;
      _message = 'Connection works';
    } on Object catch (e) {
      _isError = true;
      _message = e is LlmException ? e.message : e.toString();
    }
    if (mounted) setState(() => _testing = false);
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SettingsField(
                label: 'BASE URL',
                controller: _baseUrl,
                hint: 'https://api.openai.com/v1',
                onChanged: _clearMessage,
              ),
              SettingsField(
                label: 'API KEY',
                controller: _apiKey,
                hint: 'sk-...',
                obscure: true,
                onChanged: _clearMessage,
              ),
              SettingsField(
                label: 'MODEL NAME',
                controller: _model,
                hint: 'gpt-4o-mini',
                onChanged: _clearMessage,
              ),
              _testRow(),
            ],
          ),
        ),
      ),
      Divider(height: 1, color: BrandColors.text.withValues(alpha: 0.15)),
      _footer(),
    ],
  );

  Widget _testRow() => Row(
    children: [
      OutlinedButton(
        onPressed: _testing ? null : _test,
        style: OutlinedButton.styleFrom(
          foregroundColor: BrandColors.text,
          side: BorderSide(color: BrandColors.text.withValues(alpha: 0.3)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        child: _testing
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: BrandColors.accent1,
                ),
              )
            : const Text('Test connection'),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          _message ?? '',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: _isError ? BrandColors.accent2 : BrandColors.accent1,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );

  Widget _footer() => Padding(
    padding: const EdgeInsets.fromLTRB(24, 10, 24, 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            'Any OpenAI-compatible endpoint',
            style: TextStyle(color: BrandColors.text.withValues(alpha: 0.7)),
          ),
        ),
        TextButton(
          onPressed: widget.onClose,
          style: TextButton.styleFrom(foregroundColor: BrandColors.text),
          child: const Text('Cancel'),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: _save,
          style: FilledButton.styleFrom(
            backgroundColor: BrandColors.accent1,
            foregroundColor: BrandColors.background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          child: const Text(
            'Save',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}
