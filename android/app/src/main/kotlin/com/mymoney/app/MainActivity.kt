package com.mymoney.app

import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            NOTIFICATION_METHOD_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "isPermissionGranted" -> {
                    result.success(MoneyNotificationListenerService.isListenerEnabled(this))
                }
                "openNotificationAccessSettings" -> {
                    val intent = Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS).apply {
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                    startActivity(intent)
                    result.success(true)
                }
                "setAllowedPackages" -> {
                    @Suppress("UNCHECKED_CAST")
                    val packages = (call.argument<List<Any>>("packages") ?: emptyList())
                        .mapNotNull { it as? String }
                    MoneyNotificationListenerService.setAllowedPackages(this, packages)
                    result.success(true)
                }
                "getAllowedPackages" -> {
                    result.success(MoneyNotificationListenerService.getAllowedPackages(this))
                }
                "drainPendingEvents" -> {
                    result.success(MoneyNotificationListenerService.drainQueuedEvents(this))
                }
                else -> result.notImplemented()
            }
        }

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            NOTIFICATION_EVENT_CHANNEL,
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                MoneyNotificationListenerService.setLiveEventSink(events)
            }

            override fun onCancel(arguments: Any?) {
                MoneyNotificationListenerService.setLiveEventSink(null)
            }
        })
    }

    companion object {
        private const val NOTIFICATION_METHOD_CHANNEL = "com.mymoney.app/notifications"
        private const val NOTIFICATION_EVENT_CHANNEL = "com.mymoney.app/notification_events"
    }
}
