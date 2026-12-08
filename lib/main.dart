import 'package:material_ui/material_ui.dart';
import 'package:volume_controller/volume_controller.dart';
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
  final HttpService _httpService = HttpService();
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    // Forward the phone's media volume (not ringtone volume) to the server.
    VolumeController.instance.addListener((volume) {
      _httpService.post('Volume', 'Jump',
          queryParameters: {'volume': (100.0 * volume).toString()});
    });
  }

  @override
  void dispose() {
    VolumeController.instance.removeListener();
    super.dispose();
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

  void _dispatch(String action) => _httpService.post('Dispatch', action);

  void _next() {
    _dispatch('Next');
    setState(() => _isPlaying = true);
  }

  Future<void> _showFileInfo() async {
    final info = await _httpService.get('Dispatch', 'GetFileInfo');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(info)));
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
