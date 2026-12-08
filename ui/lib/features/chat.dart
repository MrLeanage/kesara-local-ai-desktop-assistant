import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../core/bridge.dart';
import '../core/theme.dart';
import '../components/neural_panel.dart';
import '../components/neural_orb.dart';

class ChatWorkspace extends StatefulWidget {
  const ChatWorkspace({super.key, required this.bridge});
  final Bridge bridge;
  @override
  State<ChatWorkspace> createState() => _ChatWorkspaceState();
}

class _ChatWorkspaceState extends State<ChatWorkspace> {
  final input = TextEditingController();
  final scroll = ScrollController();
  late final StreamSubscription<Map<String, dynamic>> subscription;
  final messages = <(String, String)>[];
  List<dynamic> history = [];
  String status = 'Connecting to Kesara';
  String partial = '';
  String project = '';
  String model = 'Not connected';
  String activity = 'No tool activity';
  String issue = '';
  String voiceIssue = '';
  bool taskFailed = false;
  double voiceLevel = 0;
  String? approval;
  String approvalText = '';
  bool busy = false;
  bool recording = false;
  bool speaking = false;
  bool voiceReplies = false;
  bool ready = false;
  bool projectAvailable = true;
  bool selecting = false;

  @override
  void initState() {
    super.initState();
    subscription = widget.bridge.events.listen(onEvent);
    unawaited(connect());
  }

  Future<void> connect() async {
    try {
      if (!widget.bridge.connected) {
        await widget.bridge.start();
      }
      final info = await widget.bridge.call('info') as Map;
      final items = await widget.bridge.call('history') as List;
      if (!mounted) {
        return;
      }
      setState(() {
        ready = true;
        model = '${info['provider']} · ${info['model']}';
        status = 'Ready';
        project = info['project'].toString();
        projectAvailable = info['project_available'] == true;
        history = items;
      });
    } catch (error) {
      if (mounted) {
        setState(() => status = error.toString());
      }
    }
  }

  void onEvent(Map<String, dynamic> event) {
    if (!mounted) {
      return;
    }
    final value = event['value'];
    setState(() {
      switch (event['event']) {
        case 'answer_partial':
          partial = value.toString();
        case 'answer':
          partial = '';
          messages.add(('Kesara', value.toString()));
          if (voiceReplies) {
            speaking = true;
            unawaited(speakReply(value.toString()));
          }
        case 'assistant':
        case 'tool':
          messages.add((event['event'] == 'tool' ? 'Activity' : 'Kesara', value.toString()));
          if (event['event'] == 'tool') {
            activity = value.toString();
          }
        case 'approval':
          approval = value['id'].toString();
          approvalText = value['description'].toString();
        case 'dictation':
          input.text = value.toString();
        case 'level':
          if (value is num) {
            voiceLevel = (value.toDouble() / 100).clamp(0.0, 1.0).toDouble();
          }
        case 'voice_done':
          recording = false;
          voiceLevel = 0;
        case 'speech_done':
          speaking = false;
        case 'done':
          busy = false;
          partial = '';
          approval = null;
          status = taskFailed ? 'Task failed · see conversation' : 'Ready';
          unawaited(refreshHistory());
        case 'disconnected':
          ready = false;
          busy = false;
          recording = false;
          speaking = false;
          approval = null;
          status = value.toString();
        case 'error':
          issue = value.toString();
          if (issue.startsWith('Voice unavailable') || issue.startsWith('Speech unavailable')) {
            voiceIssue = issue;
            status = 'Voice unavailable · text chat remains available';
          } else {
            taskFailed = true;
            status = 'Task requires attention';
            messages.add(('System', issue.contains('404') ? 'AI request failed (HTTP 404). Check that the configured model is installed and its endpoint is correct. See diagnostics.' : issue));
          }
        case 'status':
        case 'no_speech':
          status = value.toString();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && scroll.hasClients) {
        scroll.jumpTo(scroll.position.maxScrollExtent);
      }
    });
  }

  Future<dynamic> request(String command, [Map<String, dynamic> data = const {}]) async {
    try {
      return await widget.bridge.call(command, data);
    } catch (error) {
      if (mounted) {
        setState(() => status = error.toString());
      }
      rethrow;
    }
  }

  Future<void> chooseEngine() async {
    if (selecting || busy || recording) {
      return;
    }
    setState(() => selecting = true);
    try {
      final info = await request('model_status') as Map;
      if (!mounted) {
        return;
      }
      final selection = await showDialog<String>(context: context, builder: (context) => AlertDialog(
        title: const Text('AI engine'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Current: ${info['model']}'),
          const SizedBox(height: 12),
          const Text('NVIDIA Nemotron 3 Ultra runs in the cloud. Messages, saved preferences and selected project excerpts may be transmitted to NVIDIA. API quotas and charges depend on your account.'),
          const SizedBox(height: 12),
          Text(info['nvidia_key_available'] == true ? 'NVIDIA API key detected.' : 'Set NVIDIA_API_KEY locally, then restart Kesara.'),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          OutlinedButton(onPressed: () => Navigator.pop(context, 'ollama'), child: const Text('Use local Ollama')),
          FilledButton(onPressed: info['nvidia_key_available'] == true ? () => Navigator.pop(context, 'nvidia') : null, child: const Text('I agree · use NVIDIA')),
        ],
      ));
      if (selection == null || !mounted) {
        return;
      }
      final result = await request('select_model', {'provider': selection, 'consent': selection == 'nvidia', 'fallback': true}) as Map;
      if (mounted) {
        setState(() {
          model = "${result['provider']} · ${result['model']}";
          status = 'AI engine selected';
          issue = '';
        });
      }
    } catch (_) {} finally {
      if (mounted) {
        setState(() => selecting = false);
      }
    }
  }

  Future<void> speakReply(String text) async {
    try {
      await request('speak', {'text': text});
    } catch (_) {
      if (mounted) {
        setState(() => speaking = false);
      }
    }
  }

  Future<void> refreshHistory() async {
    try {
      final items = await request('history') as List;
      if (mounted) {
        setState(() => history = items);
      }
    } catch (_) {}
  }

  Future<void> send() async {
    final text = input.text.trim();
    if (!ready || busy || recording || selecting || !projectAvailable || text.isEmpty) {
      return;
    }
    setState(() {
      busy = true;
      taskFailed = false;
      issue = '';
      status = 'Thinking';
      messages.add(('You', text));
      input.clear();
    });
    try {
      await request('send', {'prompt': text});
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          taskFailed = true;
          input.text = text;
        });
      }
    }
  }

  Future<void> newChat([String? path]) async {
    if (selecting) {
      return;
    }
    setState(() => selecting = true);
    try {
      await request('new', {'path': ?path});
      final info = await request('info') as Map;
      if (mounted) {
        setState(() {
          messages.clear();
          taskFailed = false;
          issue = '';
          status = 'Ready';
          partial = '';
          project = info['project'].toString();
        });
      }
      await refreshHistory();
    } catch (_) {} finally {
      if (mounted) {
        setState(() => selecting = false);
      }
    }
  }

  Future<void> chooseProject() async {
    final controller = TextEditingController(text: project);
    final path = await showDialog<String>(context: context, builder: (context) => AlertDialog(
      title: const Text('Project folder'),
      content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Absolute folder path')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Open')),
      ],
    ));
    controller.dispose();
    if (path != null && path.isNotEmpty) {
      if (!mounted || selecting) {
        return;
      }
      setState(() => selecting = true);
      try {
        await request('rebind', {'path': path});
        final info = await request('info') as Map;
        if (mounted) {
          setState(() {
            project = info['project'].toString();
            projectAvailable = info['project_available'] == true;
            status = 'Ready';
            issue = '';
            taskFailed = false;
          });
        }
        await refreshHistory();
      } catch (_) {} finally {
        if (mounted) {
          setState(() => selecting = false);
        }
      }
    }
  }

  Future<void> openChat(List<dynamic> row) async {
    if (selecting) {
      return;
    }
    setState(() => selecting = true);
    try {
      final items = await request('select', {'id': row[0]}) as List;
      final info = await request('info') as Map;
      if (mounted) {
        setState(() {
          project = info['project'].toString();
          projectAvailable = info['project_available'] == true;
          status = projectAvailable ? 'Ready' : 'Archived conversation · select a project folder';
          issue = '';
          taskFailed = false;
          messages
            ..clear()
            ..addAll(items.map((r) => (r[0] == 'you' ? 'You' : 'Kesara', r[1].toString())));
          partial = '';
        });
      }
    } catch (_) {} finally {
      if (mounted) {
        setState(() => selecting = false);
      }
    }
  }

  Future<void> decide(bool allow) async {
    final token = approval;
    if (token == null) {
      return;
    }
    try {
      await request('approve', {'token': token, 'allowed': allow});
      if (mounted) {
        setState(() => approval = null);
      }
    } catch (_) {}
  }

  Future<void> toggleVoice() async {
    if (recording) {
      try {
        await request('voice_stop');
      } catch (_) {}
      return;
    }
    setState(() {
      recording = true;
      voiceIssue = '';
      voiceLevel = 0;
    });
    try {
      await request('voice_start');
    } catch (_) {
      if (mounted) {
        setState(() => recording = false);
      }
    }
  }

  Future<void> stop() async {
    try {
      await request('stop');
    } catch (_) {}
  }

  @override
  void dispose() {
    unawaited(subscription.cancel());
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1250;
    return Row(children: [
      SizedBox(width: 218, child: Column(children: [
        Padding(padding: const EdgeInsets.all(14), child: FilledButton.tonalIcon(
          onPressed: ready && !busy && !recording && !selecting ? () => newChat() : null,
          icon: const Icon(Icons.add), label: const Text('New conversation'))),
        const Padding(padding: EdgeInsets.all(8), child: Text('CONVERSATIONS')),
        Expanded(child: ListView(children: [
          for (final row in history)
            ListTile(dense: true, leading: const Icon(Icons.chat_bubble_outline),
              title: Text(row[1].toString(), maxLines: 2, overflow: TextOverflow.ellipsis),
              onTap: ready && !busy && !recording && !selecting ? () => openChat(row as List<dynamic>) : null),
        ])),
        ListTile(leading: const Icon(Icons.folder_open), title: const Text('Project workspace'),
          subtitle: Text(project, maxLines: 2, overflow: TextOverflow.ellipsis),
          onTap: ready && !busy && !recording && !selecting ? chooseProject : null),
      ])),
      const VerticalDivider(width: 1),
      Expanded(child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(24, 14, 24, 12), child: Row(children: [
          const Icon(Icons.blur_on, color: Color(0xff79e7dd)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('KESARA', style: Theme.of(context).textTheme.titleLarge),
            Text(status, maxLines: 2, overflow: TextOverflow.ellipsis),
          ])),
          if (!ready) TextButton(onPressed: connect, child: const Text('Connect')),
          IconButton(tooltip: 'AI engine settings', onPressed: ready && !busy && !recording && !selecting ? chooseEngine : null, icon: const Icon(Icons.memory)),
          FilterChip(label: const Text('Voice replies'), selected: voiceReplies,
            onSelected: (value) => setState(() => voiceReplies = value)),
        ])),
        const Divider(height: 1),
        if (!projectAvailable)
          Padding(padding: const EdgeInsets.all(12), child: NeuralPanel(child: Row(children: [
            const Expanded(child: Text('Original project unavailable. Your transcript is preserved. Choose a folder to resume.')),
            TextButton(onPressed: ready && !busy && !selecting && !recording ? chooseProject : null, child: const Text('Select folder')),
          ]))),
        if (messages.isNotEmpty || partial.isNotEmpty)
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), child: NeuralPanel(
            padding: const EdgeInsets.all(8), child: Row(children: [
              NeuralOrb(active: busy || recording || speaking, ambient: true, size: 90, listening: recording, speaking: speaking, level: voiceLevel),
              const SizedBox(width: 12),
              Expanded(child: Text(recording ? 'LISTENING' : speaking ? 'SPEAKING' : busy ? 'PROCESSING' : taskFailed ? 'ATTENTION REQUIRED' : 'NEURAL PRESENCE / STANDBY', style: const TextStyle(color: NeuralTheme.cyan, letterSpacing: 1.5))),
            ]),
          )),
        Expanded(child: messages.isEmpty && partial.isEmpty
          ? Center(child: SingleChildScrollView(padding: const EdgeInsets.all(28), child: Column(
            children: [
              NeuralOrb(active: busy || recording || speaking, ambient: true, listening: recording, speaking: speaking, level: voiceLevel),
              const SizedBox(height: 24),
              Text('What shall we accomplish?', style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(ready ? 'BACKEND / CONNECTED' : 'BACKEND / DISCONNECTED', style: const TextStyle(color: NeuralTheme.cyan, letterSpacing: 3, fontSize: 12)),
              const SizedBox(height: 24),
              Wrap(spacing: 10, runSpacing: 10, children: [
                for (final prompt in ['Inspect this project', 'Explain the architecture', 'Help me plan my work'])
                  ActionChip(label: Text(prompt), onPressed: () => input.text = prompt),
              ]),
            ],
          )))
          : ListView(controller: scroll, padding: const EdgeInsets.all(24), children: [
            for (final message in messages) bubble(message.$1, message.$2),
            if (partial.isNotEmpty) bubble('Kesara · generating', partial),
          ])),
        if (approval != null)
          Card(color: const Color(0xff352b22), child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
            const Text('Action approval required'),
            ConstrainedBox(constraints: const BoxConstraints(maxHeight: 160),
              child: SingleChildScrollView(child: SelectableText(approvalText))),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TextButton(onPressed: () => decide(false), child: const Text('Deny')),
              FilledButton(onPressed: () => decide(true), child: const Text('Allow once')),
            ]),
          ]))),
        Padding(padding: const EdgeInsets.all(18), child: NeuralPanel(
          padding: const EdgeInsets.all(12), child: Column(children: [
            TextField(controller: input, minLines: 1, maxLines: 5,
              decoration: const InputDecoration(hintText: 'Ask Kesara anything…', border: InputBorder.none)),
            Row(children: [
              IconButton(tooltip: recording ? 'Finish dictation' : 'Dictate',
                onPressed: ready && !busy && !selecting ? toggleVoice : null,
                icon: Icon(recording ? Icons.stop_circle : Icons.mic_none)),
              if (recording) const Text('Listening / transcribing'),
              const Spacer(),
              if (busy) TextButton.icon(onPressed: stop, icon: const Icon(Icons.stop), label: const Text('Stop')),
              FilledButton.icon(onPressed: ready && !busy && !recording && !selecting && projectAvailable ? send : null,
                icon: const Icon(Icons.arrow_upward), label: const Text('Send')),
            ]),
          ]),
        )),
      ])),
      if (wide) SizedBox(width: 280, child: Padding(
        padding: const EdgeInsets.all(12), child: NeuralPanel(child: ListView(children: [
          const Text('INTELLIGENCE / TELEMETRY', style: TextStyle(color: NeuralTheme.cyan, letterSpacing: 1.4, fontSize: 12)),
          const SizedBox(height: 24),
          Telemetry(label: 'AI ENGINE', value: model, icon: Icons.memory),
          Telemetry(label: 'TASK STATE', value: busy ? 'Executing / thinking' : status, icon: Icons.insights),
          Telemetry(label: 'VOICE', value: recording ? 'Capturing' : speaking ? 'Speaking' : voiceIssue.isNotEmpty ? 'Unavailable · see diagnostics' : 'Standby', icon: Icons.mic_none),
          Telemetry(label: 'SECURITY', value: approval == null ? 'Approval required for protected actions' : 'Awaiting your decision', icon: Icons.shield_outlined),
          Telemetry(label: 'PROJECT', value: projectAvailable ? project : 'Unavailable: $project', icon: Icons.folder_open),
          Telemetry(label: 'LATEST ACTIVITY', value: activity.length > 500 ? activity.substring(0, 500) : activity, icon: Icons.terminal),
          if (issue.isNotEmpty) Telemetry(label: 'LAST ERROR', value: issue, icon: Icons.error_outline),
        ])),
      )),
    ]);
  }

  Widget bubble(String role, String body) => Align(
    alignment: role == 'You' ? Alignment.centerRight : Alignment.centerLeft,
    child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 900),
      child: Card(color: role == 'You' ? const Color(0xff18394a) : const Color(0xff182337),
        child: Padding(padding: const EdgeInsets.all(16), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(role, style: const TextStyle(color: Color(0xff83e4dc), fontWeight: FontWeight.w600)),
            const SizedBox(height: 6), SelectableText(body),
          ],
        )))),
  );
}
