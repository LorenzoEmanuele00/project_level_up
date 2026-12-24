package com.lorenzoemanuele.levelup

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver
import com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver
import java.time.Instant
import java.time.ZoneId
import org.json.JSONArray
import org.json.JSONException
import org.json.JSONObject

// Internals of flutter_local_notifications 23.2.0, pinned in pubspec.yaml:
// name of both the preferences and the key of the cached notifications.
private const val PLUGIN_CACHE = "scheduled_notifications"
private const val TAG = "ReminderZoneReceiver"

private val ACTIONS = setOf(
    Intent.ACTION_TIMEZONE_CHANGED,
    // The zone may have changed while the device was off or the app old.
    Intent.ACTION_BOOT_COMPLETED,
    Intent.ACTION_MY_PACKAGE_REPLACED,
    "android.intent.action.QUICKBOOT_POWERON",
    "com.htc.intent.action.QUICKBOOT_POWERON",
)

/**
 * Keeps the pending reminders at their local time without opening the app: it
 * rewrites the zone of the entries cached by the plugin, then lets the plugin
 * arm them again (same request codes, so nothing is duplicated).
 */
class ReminderZoneReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action !in ACTIONS) return
        // It runs in the background: a failure must not crash the app. The
        // next launch plans the reminders again.
        try {
            if (repinCache(context)) {
                ScheduledNotificationBootReceiver()
                    .onReceive(context, Intent(Intent.ACTION_BOOT_COMPLETED))
            }
        } catch (e: Exception) {
            Log.e(TAG, "Reminders not moved: ${e.javaClass.simpleName}")
        }
    }

    /** Returns whether some entry has to be armed again. */
    private fun repinCache(context: Context): Boolean {
        val preferences = context.getSharedPreferences(PLUGIN_CACHE, Context.MODE_PRIVATE)
        val json = preferences.getString(PLUGIN_CACHE, null) ?: return false
        val entries = try {
            JSONArray(json)
        } catch (e: JSONException) {
            Log.e(TAG, "Unreadable cache: ${e.javaClass.simpleName}")
            return false
        }
        val zone = ZoneId.systemDefault()
        val now = Instant.now()
        val kept = JSONArray()
        var moved = false
        var dropped = false
        for (i in 0 until entries.length()) {
            val entry = entries.getJSONObject(i)
            when (val result = repinEntry(entry, zone, now)) {
                is Repin.Move -> {
                    entry.put("timeZoneName", result.zone)
                    entry.put("scheduledDateTime", result.dateTime)
                    entry.put("payload", WALL_CLOCK_PAYLOAD)
                    kept.put(entry)
                    moved = true
                }
                Repin.Drop -> {
                    cancelAlarm(context, entry.getInt("id"))
                    dropped = true
                }
                Repin.Keep -> kept.put(entry)
            }
        }
        if (moved || dropped) {
            preferences.edit().putString(PLUGIN_CACHE, kept.toString()).apply()
        }
        return moved
    }

    /** An entry that cannot be read is left to the plugin. */
    private fun repinEntry(entry: JSONObject, zone: ZoneId, now: Instant): Repin =
        try {
            val cached = CachedReminder(
                zone = entry.getString("timeZoneName"),
                dateTime = entry.getString("scheduledDateTime"),
                payload = entry.optString("payload"),
            )
            repin(cached, zone, now)
        } catch (e: Exception) {
            Log.e(TAG, "Unreadable entry: ${e.javaClass.simpleName}")
            Repin.Keep
        }

    private fun cancelAlarm(context: Context, id: Int) {
        val alarm = PendingIntent.getBroadcast(
            context,
            id,
            Intent(context, ScheduledNotificationReceiver::class.java),
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
        ) ?: return
        context.getSystemService(AlarmManager::class.java).cancel(alarm)
        alarm.cancel()
    }
}
