import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Private child process transport. No listening port or credentials in Dart.
class Bridge {
  Process? _process;
  final _events = StreamController<Map<String, dynamic>>.broadcast();
  final _pending = <int, Completer<dynamic>>{};
  int _sequence = 0;
  bool _closed = false;
  Stream<Map<String, dynamic>> get events => _events.stream;
  bool get connected => _process != null;

  Future<void> start() async {
    if (_closed || connected) {
      throw StateError('Bridge cannot be started');
    }
    final root = Platform.environment['KESARA_ROOT'];
    final python = Platform.environment['KESARA_PYTHON'];
    if (root == null || python == null) {
      throw StateError('Launch with Start Kesara Flutter.cmd');
    }
    final process = await Process.start(python, ['-u', '-m', 'src.bridge.server'],
        workingDirectory: root);
    if (_closed) {
      process.kill();
      return;
    }
    _process = process;
    process.stdout.transform(utf8.decoder).transform(const LineSplitter()).listen(
      (line) {
        try {
          final message = jsonDecode(line) as Map<String, dynamic>;
          if (message.containsKey('event')) {
            if (!_closed) {
              _events.add(message);
            }
          } else {
            final pending = _pending.remove(message['id']);
            if (message.containsKey('error')) {
              pending?.completeError(StateError(message['error'].toString()));
            } else {
              pending?.complete(message['result']);
            }
          }
        } catch (_) {
          if (!_closed) {
            _events.add({'event': 'error', 'value': 'Invalid backend response'});
          }
        }
      },
      onError: (Object error) => _disconnect(),
    );
    process.stderr.drain<void>();
    unawaited(process.exitCode.then((_) => _disconnect()));
  }

  void _disconnect() {
    _process = null;
    for (final pending in _pending.values) {
      if (!pending.isCompleted) {
        pending.completeError(StateError('Backend disconnected'));
      }
    }
    _pending.clear();
    if (!_closed) {
      _events.add({'event': 'disconnected', 'value': 'Backend disconnected'});
    }
  }

  Future<dynamic> call(String command, [Map<String, dynamic> data = const {}]) async {
    final process = _process;
    if (process == null) {
      throw StateError('Backend not connected');
    }
    final id = ++_sequence;
    final pending = Completer<dynamic>();
    _pending[id] = pending;
    try {
      process.stdin.writeln(jsonEncode({...data, 'command': command, 'id': id}));
      return await pending.future.timeout(const Duration(seconds: 20));
    } finally {
      _pending.remove(id);
    }
  }

  void close() {
    _closed = true;
    _process?.stdin.close();
    _process?.kill();
    _disconnect();
    unawaited(_events.close());
  }
}
