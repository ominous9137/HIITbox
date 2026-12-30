package app.hiitbox.timer

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val music by lazy { MusicFocus(this) }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hiitbox/music")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "duck" -> result.success(music.duck())
                    "release" -> result.success(music.release())
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        music.release()
        super.onDestroy()
    }
}
