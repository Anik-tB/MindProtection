package com.mindprotection.mind_protection.blocking

import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Process
import android.provider.Settings
import android.telecom.TelecomManager
import java.time.LocalDate
import java.time.ZoneId

/** Questions about the apps on this phone. */
class DeviceApps(private val context: Context) {
    private val packages: PackageManager = context.packageManager

    fun label(pkg: String): String = try {
        packages.getApplicationLabel(packages.getApplicationInfo(pkg, 0)).toString()
    } catch (_: PackageManager.NameNotFoundException) {
        pkg
    }

    /** Apps with an icon in the launcher. */
    fun launchable(): List<Map<String, String>> {
        val launcher = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val free = neverBlocked()
        return packages.queryIntentActivities(launcher, 0)
            .map { it.activityInfo.packageName }.distinct().filter { it !in free }
            .map { mapOf("packageName" to it, "appName" to label(it)) }
            .sortedBy { it.getValue("appName").lowercase() }
    }

    /** Apps that must stay open whatever is blocked. */
    fun neverBlocked(): Set<String> {
        fun handlers(intent: Intent) = packages.queryIntentActivities(intent, 0).map { it.activityInfo.packageName }
        val dialer = context.getSystemService(TelecomManager::class.java)?.defaultDialerPackage
        return buildSet {
            add(context.packageName)
            add("com.android.systemui")
            add("com.android.phone")
            add("com.android.server.telecom")
            add("com.android.incallui")
            add("com.google.android.permissioncontroller")
            add("com.android.permissioncontroller")
            add("com.google.android.apps.safetyhub")
            dialer?.let(::add)
            addAll(handlers(Intent(Intent.ACTION_DIAL, Uri.parse("tel:"))))
            addAll(handlers(Intent(Settings.ACTION_SETTINGS)))
            addAll(handlers(Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME)))
            keyboard()?.let(::add)
        }
    }

    private fun keyboard(): String? =
        Settings.Secure.getString(context.contentResolver, Settings.Secure.DEFAULT_INPUT_METHOD)?.substringBefore('/')

    fun mayReadUsage(): Boolean {
        val ops = context.getSystemService(AppOpsManager::class.java)
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            ops.unsafeCheckOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), context.packageName)
        } else {
            @Suppress("DEPRECATION")
            ops.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), context.packageName)
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    /** Milliseconds on the screen since midnight, for each app. */
    fun usageToday(): Map<String, Long> {
        if (!mayReadUsage()) return emptyMap()
        val zone = ZoneId.systemDefault()
        val start = LocalDate.now(zone).atStartOfDay(zone).toInstant().toEpochMilli()
        val now = System.currentTimeMillis()
        val events = context.getSystemService(UsageStatsManager::class.java)?.queryEvents(start, now)
            ?: return emptyMap()
        val moments = ArrayList<UsageMoment>()
        val event = UsageEvents.Event()
        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            val name = event.packageName ?: continue
            @Suppress("DEPRECATION")
            when (event.eventType) {
                UsageEvents.Event.MOVE_TO_FOREGROUND -> moments += UsageMoment(name, event.timeStamp, true)
                UsageEvents.Event.MOVE_TO_BACKGROUND -> moments += UsageMoment(name, event.timeStamp, false)
                UsageEvents.Event.SCREEN_NON_INTERACTIVE, UsageEvents.Event.DEVICE_SHUTDOWN ->
                    moments += UsageMoment(name, event.timeStamp, opened = false, screenOff = true)
            }
        }
        return UsageCounter.millisByApp(moments, start, now)
    }
}
