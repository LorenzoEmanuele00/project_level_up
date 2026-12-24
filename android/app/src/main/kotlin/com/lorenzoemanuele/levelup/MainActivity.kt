package com.lorenzoemanuele.levelup

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.time.ZoneId

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The reminders are scheduled with the name of the device zone.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "levelup/reminder_clock")
            .setMethodCallHandler { call, result ->
                if (call.method == "timeZoneName") {
                    result.success(ZoneId.systemDefault().id)
                } else {
                    result.notImplemented()
                }
            }
    }
}
