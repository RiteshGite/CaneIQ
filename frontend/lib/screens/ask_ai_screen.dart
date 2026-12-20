import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sugar_ai/l10n/app_localizations.dart';
import 'package:sugar_ai/services/farm_chat.dart';
import 'package:sugar_ai/theme/app_theme.dart';
import 'field_selector.dart';

class AskAiScreen extends StatefulWidget {
  const AskAiScreen({super.key, this.source});
  final FarmChat? source;

  @override
  State<AskAiScreen> createState() => _AskAiScreenState();
}

class _AskAiScreenState extends State<AskAiScreen> {
  static const channel = MethodChannel('in.caneiq.android/chat');
  final input = TextEditingController();
  final scroll = ScrollController();
  final turns = <ChatTurn>[];
  late final source = widget.source ?? FarmChat();
  List<FarmReading> readings = [];
  String? status, error, operation, pending;
  String response = '';
  int progress = 0;
  bool loading = true;
  bool get busy => operation != null;
  AppLocalizations get loc => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    channel.setMethodCallHandler((call) async {
      if (!mounted) return;
      if (call.method == 'progress' && operation == 'download') {
        setState(() => progress = call.arguments as int);
      } else if (call.method == 'token' && operation == 'ask') {
        setState(() => response += call.arguments as String);
        _bottom();
      }
    });
    _status();
    _load();
  }

  Future<void> _status() async {
    String? state;
    try {
      state = await channel.invokeMethod<String>('status');
    } on MissingPluginException {
      state = 'unsupported';
    } on PlatformException {
      state = 'unsupported';
    }
    if (mounted) setState(() => status = state);
  }

  Future<void> _load({String? selected}) async {
    setState(() {
      loading = true;
      error = null;
      if (selected != null) {
        turns.clear();
        input.clear();
      }
    });
    try {
      final fields = await source.load(selected: selected);
      if (mounted) setState(() => readings = fields);
    } catch (_) {
      if (mounted) {
        setState(() {
          readings = [];
          error = 'context';
        });
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    channel.setMethodCallHandler(null);
    if (busy) channel.invokeMethod<void>('stop');
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  void _bottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && scroll.hasClients) {
        scroll.jumpTo(scroll.position.maxScrollExtent);
      }
    });
  }

  Future<void> _run(String action) async {
    if (busy) return;
    final question = input.text.trim();
    final ask = action == 'ask';
    if (ask && (loading || status != 'ready' || question.isEmpty)) return;
    setState(() {
      operation = action;
      error = null;
      progress = 0;
      if (ask) {
        pending = question;
        input.clear();
      }
    });
    if (ask) _bottom();
    try {
      await channel.invokeMethod<void>(
        action,
        ask
            ? {
              'system': FarmChat.instructions(
                readings,
                Localizations.localeOf(context).languageCode,
                turns,
              ),
              'question': question,
            }
            : null,
      );
      if (!mounted) return;
      if (ask) {
        if (response.trim().isEmpty) throw PlatformException(code: 'ask');
        turns.add((question: question, answer: response.trim()));
      } else if (action == 'remove') {
        turns.clear();
      }
    } on PlatformException catch (e) {
      if (!mounted) return;
      if (e.code != 'cancelled') error = e.code;
      if (ask) input.text = question;
    } finally {
      if (mounted && !ask) await _status();
      if (mounted) {
        setState(() {
          operation = null;
          pending = null;
          response = '';
        });
      }
    }
    if (ask && turns.isNotEmpty) _bottom();
  }

  Widget _bubble(String text, {bool user = false}) => Align(
    alignment: user ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * .86,
      ),
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: user ? AppTheme.forestGreen : Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: SelectableText(
        text,
        style: TextStyle(
          fontSize: 16,
          color: user ? Colors.white : Colors.black87,
        ),
      ),
    ),
  );

  Widget _install() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 22),
      const Icon(
        Icons.offline_bolt_outlined,
        size: 40,
        color: AppTheme.forestGreen,
      ),
      const SizedBox(height: 12),
      Text(loc.chatTitle, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 8),
      Text(loc.chatIntro),
      const SizedBox(height: 14),
      if (busy) ...[
        LinearProgressIndicator(value: progress > 0 ? progress / 100 : null),
        TextButton.icon(
          onPressed: _stop,
          icon: const Icon(Icons.pause),
          label: Text('${loc.chatStop} · $progress%'),
        ),
      ] else
        FilledButton.icon(
          onPressed: () => _run('download'),
          icon: const Icon(Icons.download),
          label: Text(
            '${status == 'partial' ? loc.chatResume : loc.chatInstall} · 343 MB',
          ),
        ),
      const SizedBox(height: 16),
      const Text('Qwen3-0.6B · Apache 2.0 · Hugging Face'),
    ],
  );

  Future<void> _stop() => channel.invokeMethod<void>('stop');

  Widget _facts() => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    title: Text('${loc.chatFields} · ${readings.length}'),
    subtitle: Text(
      [
        '${loc.chatMoisture} · ${readings.first.percent}',
        if (FarmChat.lowest(readings) case final String low)
          '${loc.chatLowest} · $low',
      ].join('\n'),
    ),
    children: [
      for (final r in readings)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(r.field.name),
          subtitle: Text(
            [
              '${loc.currentWeather} · ${r.weather["temperature"] ?? loc.chatMissing}   ${r.weather["humidity"] ?? ""}',
              '${loc.chatMoisture} · ${r.percent}',
              if (r.satellite?['mean_ndvi'] case final num ndvi)
                'NDVI · ${ndvi.toStringAsFixed(3)} · ${r.satellite?["observation_date"] ?? "—"}',
              ...r.forecast,
            ].join('\n'),
          ),
        ),
      const Text('Open-Meteo · Sentinel-2'),
    ],
  );

  Widget _messages() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (loading)
        const LinearProgressIndicator()
      else if (readings.isNotEmpty) ...[
        IgnorePointer(
          ignoring: busy,
          child: FieldSelector(
            fields: readings.map((r) => r.field).toList(),
            onSelected: (id) => _load(selected: id),
          ),
        ),
        _facts(),
      ] else if (error != 'context')
        Text(loc.chatGeneral),
      const SizedBox(height: 8),
      Text(loc.chatCaution, style: Theme.of(context).textTheme.bodySmall),
      if (turns.isEmpty && pending == null && !loading) ...[
        const SizedBox(height: 24),
        Text(loc.chatTitle, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        for (final example in [
          if (readings.firstOrNull?.moisture != null) loc.chatMoistureQuestion,
          if (FarmChat.lowest(readings) != null) loc.chatIrrigation,
          if (readings.firstOrNull?.forecast.isNotEmpty == true)
            loc.chatForecastQuestion,
          if (readings.firstOrNull?.satellite?['mean_ndvi'] is num)
            loc.chatNdviQuestion,
          loc.chatCheck,
          loc.chatLeavesQuestion,
          loc.chatPestsQuestion,
          loc.chatRainQuestion,
          loc.chatMulchQuestion,
        ])
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              tapTargetSize: MaterialTapTargetSize.padded,
              alignment: Alignment.centerLeft,
              minimumSize: const Size.fromHeight(48),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            onPressed: () {
              input.text = example;
              _run('ask');
            },
            child: Row(
              children: [
                Expanded(child: Text(example)),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, size: 18),
              ],
            ),
          ),
      ],
      for (final turn in turns) ...[
        _bubble(turn.question, user: true),
        _bubble(turn.answer),
      ],
      if (pending != null) ...[
        _bubble(pending!, user: true),
        if (response.isNotEmpty)
          _bubble(response)
        else
          Row(
            children: [
              const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(loc.chatThinking)),
            ],
          ),
      ],
    ],
  );
  String _errorText() => switch (error) {
    'storage' => loc.chatStorage,
    'download' => loc.chatDownloadError,
    'unsupported' => loc.chatUnsupported,
    'context' => loc.chatContextError,
    _ => loc.chatError,
  };

  @override
  Widget build(BuildContext context) {
    final ready = status == 'ready';
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppTheme.forestGreen,
        foregroundColor: Colors.white,
        title: const Text(
          'CaneIQ · Qwen3',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        actions: [
          if (ready)
            IconButton(
              tooltip: loc.chatRefresh,
              onPressed:
                  busy || loading
                      ? null
                      : () {
                        source.api.clearCache();
                        _load();
                      },
              icon: const Icon(Icons.refresh),
            ),
          if (!busy && (ready || status == 'partial'))
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'remove') {
                  _run('remove');
                } else {
                  setState(turns.clear);
                }
              },
              itemBuilder:
                  (_) => [
                    if (ready)
                      PopupMenuItem(value: 'clear', child: Text(loc.chatClear)),
                    PopupMenuItem(value: 'remove', child: Text(loc.chatRemove)),
                  ],
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.all(16),
                children: [
                  if (status == null)
                    const LinearProgressIndicator()
                  else if (status == 'unsupported')
                    Text(loc.chatUnsupported)
                  else if (!ready)
                    _install()
                  else
                    _messages(),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        _errorText(),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (ready)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: input,
                        readOnly: busy,
                        minLines: 1,
                        maxLines: 3,
                        maxLength: 250,
                        maxLengthEnforcement: MaxLengthEnforcement.enforced,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _run('ask'),
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: loc.chatQuestion,
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: busy ? loc.chatStop : loc.askToAI,
                      onPressed:
                          busy
                              ? _stop
                              : loading
                              ? null
                              : () => _run('ask'),
                      icon: Icon(busy ? Icons.stop : Icons.send),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
