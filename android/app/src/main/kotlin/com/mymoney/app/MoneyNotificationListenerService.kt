package com.mymoney.app

import android.content.ComponentName
import android.content.Context
import android.app.Notification
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import io.flutter.plugin.common.EventChannel
import org.json.JSONArray
import org.json.JSONObject

class MoneyNotificationListenerService : NotificationListenerService() {

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        val statusBarNotification = sbn ?: return
        val pkg = statusBarNotification.packageName ?: return
        if (pkg == applicationContext.packageName) return

        val allowed = getAllowedPackages(applicationContext)
        if (allowed.isEmpty()) return
        val matchesPackage = allowed.any { it == "*" || it.equals(pkg, ignoreCase = true) }
        if (!matchesPackage) return

        val extras = statusBarNotification.notification?.extras ?: return
        val title = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString()?.trim().orEmpty()
        val bigText = extras.getCharSequence(Notification.EXTRA_BIG_TEXT)?.toString()?.trim()
        val normalText = extras.getCharSequence(Notification.EXTRA_TEXT)?.toString()?.trim()
        val subText = extras.getCharSequence(Notification.EXTRA_SUB_TEXT)?.toString()?.trim()
        val text = when {
            !bigText.isNullOrEmpty() -> bigText
            !normalText.isNullOrEmpty() -> normalText
            !subText.isNullOrEmpty() -> subText
            else -> ""
        }

        if (title.isEmpty() && text.isEmpty()) return

        val receivedAt = statusBarNotification.postTime
        val payload = hashMapOf<String, Any>(
            "packageName" to pkg,
            "title" to title,
            "text" to text,
            "receivedAt" to receivedAt,
        )

        val sink = synchronized(lock) { liveEventSink }
        if (sink != null) {
            mainHandler.post {
                try {
                    sink.success(payload)
                } catch (_: Exception) {
                    enqueueEvent(applicationContext, pkg, title, text, receivedAt)
                }
            }
        } else {
            enqueueEvent(applicationContext, pkg, title, text, receivedAt)
        }
    }

    companion object {
        private const val PREFS_NAME = "mymoney_notification_prefs"
        private const val KEY_ALLOWED_PACKAGES = "allowed_packages"
        private const val KEY_PENDING_EVENTS = "pending_events"
        private const val MAX_PENDING_EVENTS = 200

        private val lock = Any()
        private val mainHandler = Handler(Looper.getMainLooper())
        @Volatile
        private var liveEventSink: EventChannel.EventSink? = null

        fun setLiveEventSink(sink: EventChannel.EventSink?) {
            synchronized(lock) {
                liveEventSink = sink
            }
        }

        fun setAllowedPackages(context: Context, packages: List<String>) {
            synchronized(lock) {
                val cleaned = packages
                    .map { it.trim() }
                    .filter { it.isNotEmpty() }
                    .toSet()
                context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                    .edit()
                    .putStringSet(KEY_ALLOWED_PACKAGES, cleaned)
                    .apply()
            }
        }

        fun getAllowedPackages(context: Context): List<String> {
            synchronized(lock) {
                val set = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                    .getStringSet(KEY_ALLOWED_PACKAGES, emptySet())
                    ?: emptySet()
                return set.toList().sorted()
            }
        }

        private fun enqueueEvent(
            context: Context,
            packageName: String,
            title: String,
            text: String,
            receivedAt: Long,
        ) {
            synchronized(lock) {
                val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                val existingRaw = prefs.getString(KEY_PENDING_EVENTS, "[]") ?: "[]"
                val existing = try {
                    JSONArray(existingRaw)
                } catch (_: Exception) {
                    JSONArray()
                }

                val item = JSONObject().apply {
                    put("packageName", packageName)
                    put("title", title)
                    put("text", text)
                    put("receivedAt", receivedAt)
                }
                existing.put(item)

                val trimmed = JSONArray()
                val startIndex = if (existing.length() > MAX_PENDING_EVENTS) {
                    existing.length() - MAX_PENDING_EVENTS
                } else {
                    0
                }
                for (i in startIndex until existing.length()) {
                    trimmed.put(existing.getJSONObject(i))
                }

                prefs.edit().putString(KEY_PENDING_EVENTS, trimmed.toString()).apply()
            }
        }

        fun drainQueuedEvents(context: Context): List<Map<String, Any>> {
            synchronized(lock) {
                val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                val raw = prefs.getString(KEY_PENDING_EVENTS, "[]") ?: "[]"
                prefs.edit().remove(KEY_PENDING_EVENTS).apply()

                val array = try {
                    JSONArray(raw)
                } catch (_: Exception) {
                    return emptyList()
                }

                val result = ArrayList<Map<String, Any>>(array.length())
                for (i in 0 until array.length()) {
                    val obj = array.optJSONObject(i) ?: continue
                    result.add(
                        hashMapOf(
                            "packageName" to obj.optString("packageName", ""),
                            "title" to obj.optString("title", ""),
                            "text" to obj.optString("text", ""),
                            "receivedAt" to obj.optLong("receivedAt", System.currentTimeMillis()),
                        ),
                    )
                }
                return result
            }
        }

        fun isListenerEnabled(context: Context): Boolean {
            val enabledListeners = Settings.Secure.getString(
                context.contentResolver,
                "enabled_notification_listeners",
            ) ?: return false
            val component = ComponentName(context, MoneyNotificationListenerService::class.java)
            val fullName = component.flattenToString()
            val shortName = component.flattenToShortString()
            return enabledListeners.split(":").any {
                it.equals(fullName, ignoreCase = true) || it.equals(shortName, ignoreCase = true)
            }
        }
    }
}
