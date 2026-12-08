// import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import './http_service.dart';

// import 'package:perfect_volume_control/perfect_volume_control.dart';
// import 'package:flutter_android_volume_keydown/flutter_android_volume_keydown.dart';
// import 'package:hardware_buttons/hardware_buttons.dart';

import 'package:volume_controller/volume_controller.dart';
// import 'package:volume_watcher/volume_watcher.dart';

void main() => runApp(const DispatchApp());
class DispatchApp extends StatelessWidget {
  const DispatchApp({Key? key}) : super(key: key);
  @override Widget build(BuildContext context) {

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        appBarTheme: const AppBarTheme(backgroundColor: Colors.black),
        // iconTheme: const IconThemeData(color: Colors.blue)
      ),
      home: const DispatchHomePage(title: 'Dispatch'),
    );

  }
}

class DispatchHomePage extends StatefulWidget {
  const DispatchHomePage({Key? key, required this.title}) : super(key: key);
  final String title;
  @override State<DispatchHomePage> createState() => _DispatchHomePageState();
}
class _DispatchHomePageState extends State<DispatchHomePage> {
  final HttpService _httpService = HttpService();
  double currentvol = 0.5;
  bool _isPlaying = false;
  // int? _volumeListenerId;
  final FocusNode _focusNode = FocusNode();
  // late FocusAttachment _focusAttachment;

  @override void initState() {
    super.initState();
    
    // [perfect_volume_control](// https://www.fluttercampus.com/guide/239/listen-volume-button-press/
    // Increments by steps of 5, but essentially works (listens to media volume, not ringtone volume).
    // Future.delayed(Duration.zero, () async {
    //   currentvol = await PerfectVolumeControl.getVolume(); // // Initialize current volume.
    //   setState(() {});
    // });
    // PerfectVolumeControl.stream.listen((volume) {
    //   print(volume);
    //   if(volume != currentvol){
    //     if(volume > currentvol){ print('Perfect up'); }
    //     else { print('Perfect down'); }
    //   }
    //    setState(() => currentvol = volume);
    // });

    // [flutter_android_volume_keydown](https://pub.dev/packages/flutter_android_volume_keydown
    // Requires FlutterAndroidVolumeKeydownActivity in MainActivity.kt, which causes an error.
   
    // [hardware_buttons](https://pub.dev/packages/hardware_buttons)
    // Error at launch: uses a deprecated version of Android
    
    // https://pub.dev/packages/volume_controller
    // Works (listens to media volume, not ringtone volume), fires just once
    // VolumeController().listener((volume) {
    // 2025.01.09 fix
    VolumeController.instance.addListener((volume) {
      // volume_controller 3.7+ only reports actual changes, so no throttling is needed.
      // _httpService.post('Volume', 'Jump', body: 100.0 * volume);
      _httpService.post('Volume', 'Jump', queryParameters: {'volume': (100.0 * volume).toString()});
      print(volume);
    });

    // volume_watcher
    // https://stackoverflow.com/a/66128140/3559724
    // VolumeWatcher(
    //   onVolumeChangeListener: (double volume) {
    //   print(volume);
    // });

    // _volumeListenerId = VolumeWatcher.addListener((volume) {
    //   print(volume);
    // });

    // _focusAttachment = _focusNode.attach(context, onKeyEvent: (node, event) {
    //   if (event.logicalKey == LogicalKeyboardKey.enter)
    //   {
    //     print("value : enter");
    //   }
    //   return KeyEventResult.handled;
    // });
    // _focusNode.requestFocus();

    // print(PerfectVolumeControl.getVolume());
    
    // TODO: rewrite using custom platform channels.

  }

  @override void dispose() {
    // VolumeController().removeListener();
    // 2025.01.09 fix
    VolumeController.instance.removeListener();
    // VolumeWatcher.removeListener(_volumeListenerId);
    _focusNode.dispose();
    super.dispose();
  }

  void _showSnackBar(BuildContext context, String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  // void _handlePhysicalKey(PhysicalKeyboardKey key) {
  //   print('Key pressed');
  //    if(_throttle) {
  //     _throttle = false;
  //   } else {
  //     _throttle = true;
  //     if(key == PhysicalKeyboardKey.audioVolumeUp) { print('Up'); _httpService.post('Volume', 'Up'); }
  //     if(key == PhysicalKeyboardKey.audioVolumeDown) { print('Down'); _httpService.post('Volume', 'Down'); }
  //   }
  // }
  @override Widget build(BuildContext context) {
    FocusScope.of(context).requestFocus(_focusNode);

    // return KeyboardListener( // https://stackoverflow.com/a/72291226/3559724
    //   autofocus: true,
    //   // onKey: (RawKeyEvent event) => print(event),
    //   // onKeyEvent: (KeyEvent event) => _handlePhysicalKey(event.physicalKey),
    //   focusNode: _focusNode,
    //   child: 
      
      return Scaffold(
        appBar: AppBar(title: Text(widget.title), actions: [
          IconButton(onPressed: () => _httpService.get('Dispatch', 'GetFileInfo').then((value) => _showSnackBar(context, value)), icon: const Icon(Icons.info)) // Icons.flash_on
        ]),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // const Text('Port:'),
            // TextField(controller: portC,),
            Row(
              // crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                IconButton(icon: const Icon(Icons.replay), onPressed: _isPlaying ? () => _httpService.post('Dispatch', 'ReRun') : null),
                const SizedBox(width: 30),
                if(!_isPlaying) IconButton(icon: const Icon(Icons.play_arrow), onPressed: () { _httpService.post('Dispatch', 'Next'); setState(() => _isPlaying = true); }),
                if(_isPlaying) IconButton(icon: const Icon(Icons.skip_next), onPressed: () => _httpService.post('Dispatch', 'Next')),
                const SizedBox(width: 30),
                IconButton(icon: Icon(Icons.check, color: _isPlaying ? Colors.green : Colors.grey), onPressed: _isPlaying ? () => _httpService.post('Dispatch', 'Move') : null),
                const SizedBox(width: 30),
                IconButton(icon: Icon(Icons.delete_forever, color: _isPlaying ? Colors.red : Colors.grey), onPressed: _isPlaying ? () => _confirmDelete(context) : null),
              ],
            ),
          ],
        ),
      // ),
    );

  }

  // Source: https://www.kindacode.com/article/how-to-make-a-confirm-dialog-in-flutter/
  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('Please Confirm'),
          content: const Text('Are you sure to delete?'),
          actions: [
            
            // Yes.
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();  // Close the dialog
                _httpService.post('Dispatch', 'Delete'); // The main action
              },
              child: const Text('Yes')
            ),

            // No.
            TextButton(
              onPressed: () => Navigator.of(context).pop(), // Close the dialog.
              child: const Text('No')
            )

          ],
        );
      }
    );
  }
}
