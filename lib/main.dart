import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'http_service.dart';

void main() => runApp(const DispatchApp());

class DispatchApp extends StatelessWidget {
  const DispatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Dispatch',
      theme: ThemeData(primarySwatch: Colors.blue, appBarTheme: const AppBarTheme(backgroundColor: Colors.black)),
      home: const DispatchHomePage(title: 'Dispatch'),
    );
  }
}

class DispatchHomePage extends StatefulWidget {
  const DispatchHomePage({super.key, required this.title});
  final String title;
  @override State<DispatchHomePage> createState() => _DispatchHomePageState();
}

class _DispatchHomePageState extends State<DispatchHomePage> {
  // Volume buttons are intercepted in MainActivity.kt.
  static const MethodChannel _volumeChannel = MethodChannel('dispatch/volume');
  static const double _volumeStep = 2; // PC volume percent per button press.

  final HttpService _httpService = HttpService();
  bool _isPlaying = false;
  double? _volume;
  bool _isSendingVolume = false;

  @override
  void initState() {
    super.initState();
    _volumeChannel.setMethodCallHandler((call) async {
      if (call.method == 'step') _stepVolume(call.arguments as int);
    });
    _initVolume();
  }

  @override
  void dispose() {
    _volumeChannel.setMethodCallHandler(null);
    super.dispose();
  }

  // Start from the phone's media volume; the buttons then only change the PC's.
  Future<void> _initVolume() async {
    _volume = await _volumeChannel.invokeMethod<double>('getVolume');
    await _sendVolume();
  }

  void _stepVolume(int direction) {
    final volume = _volume;
    if (volume == null) return;
    _volume = (volume + direction * _volumeStep).clamp(0.0, 100.0);
    _sendVolume();
  }

  // One request at a time, so a held button can't deliver levels out of order.
  Future<void> _sendVolume() async {
    if (_isSendingVolume) return;
    _isSendingVolume = true;
    try {
      double? sent;
      while (sent != _volume) {
        sent = _volume;
        await _httpService.post('Volume', 'Jump', queryParameters: {'volume': sent.toString()});
      }
    } on Exception catch (e) {
      // Unreachable backend or non-200 reply; the next button press retries.
      _showError("Couldn't set the PC volume", e);
    } finally {
      _isSendingVolume = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.info),
            onPressed: _showFileInfo,
          ),
        ],
      ),
      body: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(icon: const Icon(Icons.replay), onPressed: _isPlaying ? () => _dispatch('ReRun') : null),
            const SizedBox(width: 30),
            IconButton(icon: Icon(_isPlaying ? Icons.skip_next : Icons.play_arrow), onPressed: _next),
            const SizedBox(width: 30),
            IconButton(icon: Icon(Icons.check, color: _isPlaying ? Colors.green : Colors.grey), onPressed: _isPlaying ? () => _dispatch('Move') : null),
            const SizedBox(width: 30),
            IconButton(icon: Icon(Icons.delete_forever, color: _isPlaying ? Colors.red : Colors.grey), onPressed: _isPlaying ? _confirmDelete : null),
          ],
        ),
      ),
    );
  }

  Future<bool> _dispatch(String action) async {
    try {
      await _httpService.post('Dispatch', action);
      return true;
    } on Exception catch (e) {
      final what = switch (action) {
        'Next' => 'play the next file',
        'ReRun' => 'replay the file',
        'Move' => 'move the file',
        'Delete' => 'delete the file',
        _ => 'reach the PC',
      };
      _showError("Couldn't $what", e);
      return false;
    }
  }

  void _showError(String message, Exception e) {
    debugPrint('$message: $e');
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _next() async {
    if (await _dispatch('Next') && mounted) {
      setState(() => _isPlaying = true);
    }
  }

  Future<void> _showFileInfo() async {
    try {
      final info = await _httpService.get('Dispatch', 'GetFileInfo');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(info)));
    } on Exception catch (e) {
      _showError("Couldn't get the file info", e);
    }
  }

  // Source: https://www.kindacode.com/article/how-to-make-a-confirm-dialog-in-flutter/
  void _confirmDelete() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Please Confirm'),
        content: const Text('Are you sure to delete?'),
        actions: [
          TextButton(onPressed: () { Navigator.of(dialogContext).pop(); _dispatch('Delete'); }, child: const Text('Yes')),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('No')),
        ],
      ),
    );
  }
}
