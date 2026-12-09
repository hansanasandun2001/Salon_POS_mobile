package lk.salora.pos

import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// local_auth (fingerprint / face prompt) needs a FragmentActivity.
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // "secure(true/false)": FLAG_SECURE blocks screenshots, screen
        // recording and the Recents thumbnail. Used on the lock screen only
        // (owner decision 2026-12-03); see lib/core/platform/secure_screen.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "lk.salora.pos/screen")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "secure" -> {
                        if (call.arguments == true) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                        result.success(null)
                    }
                    // { rooted, emulator } for the one-time warning (lib/core/platform/device_integrity.dart).
                    "integrity" -> result.success(
                        mapOf(
                            "rooted" to DeviceIntegrity.isRooted(),
                            "emulator" to DeviceIntegrity.isEmulator(),
                        ),
                    )
                    else -> result.notImplemented()
                }
            }
    }
}
