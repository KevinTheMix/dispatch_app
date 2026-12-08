package com.example.dispatch

import android.content.Context
import android.media.AudioManager
import android.view.KeyEvent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var volumeChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dispatch/volume")
        channel.setMethodCallHandler { call, result ->
            if (call.method == "getVolume") {
                val audio = getSystemService(Context.AUDIO_SERVICE) as AudioManager
                val current = audio.getStreamVolume(AudioManager.STREAM_MUSIC)
                val max = audio.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
                result.success(100.0 * current / max)
            } else {
                result.notImplemented()
            }
        }
        volumeChannel = channel
    }

    // Consume the volume buttons while the app is in front, so the phone's volume stays put.
    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        val direction = when (event.keyCode) {
            KeyEvent.KEYCODE_VOLUME_UP -> 1
            KeyEvent.KEYCODE_VOLUME_DOWN -> -1
            else -> return super.dispatchKeyEvent(event)
        }
        // Holding a button repeats ACTION_DOWN; ACTION_UP is swallowed too.
        if (event.action == KeyEvent.ACTION_DOWN) {
            volumeChannel?.invokeMethod("step", direction)
        }
        return true
    }
}
