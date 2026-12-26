package com.mindprotection.mind_protection

import android.Manifest
import android.app.admin.DevicePolicyManager
import android.content.ActivityNotFoundException
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.view.WindowManager
import com.mindprotection.mind_protection.blocking.DeviceApps
import com.mindprotection.mind_protection.blocking.PolicyStore
import com.mindprotection.mind_protection.reminders.Reminder
import com.mindprotection.mind_protection.reminders.ReminderScheduler
import com.mindprotection.mind_protection.services.AntiUninstallDeviceAdminReceiver
import com.mindprotection.mind_protection.services.AppBlockingAccessibilityService
import com.mindprotection.mind_protection.services.NotificationVaultListener
import com.mindprotection.mind_protection.services.VaultStore
import com.mindprotection.mind_protection.sound.SoundPlayer
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {
    private val apps by lazy { DeviceApps(this) }
    private val policies by lazy { PolicyStore(this) }
    private val reminders by lazy { ReminderScheduler(this) }
    private val vault by lazy { VaultStore(this) }
    private val sounds = SoundPlayer()
    private var permissionAnswer: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "com.mindprotection.blocking").setMethodCallHandler(::onBlockingCall)
        MethodChannel(messenger, "com.mindprotection.notifications").setMethodCallHandler(::onNotificationCall)
        MethodChannel(messenger, "com.mindprotection.sound").setMethodCallHandler(::onSoundCall)
    }

    override fun onDestroy() {
        sounds.stop()
        super.onDestroy()
    }

    private fun onBlockingCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getPolicy" -> result.success(PolicyStore.toJson(policies.read()))
            "setPolicy" -> {
                policies.write(PolicyStore.fromJson(call.argument<String>("policy").orEmpty()))
                result.success(true)
            }
            "checkUsageStatsPermission" -> result.success(apps.mayReadUsage())
            "requestUsageStatsPermission" -> result.success(open(Settings.ACTION_USAGE_ACCESS_SETTINGS))
            "checkAccessibilityPermission" ->
                result.success(isServiceOn("enabled_accessibility_services", AppBlockingAccessibilityService::class.java))
            "requestAccessibilityPermission" -> result.success(open(Settings.ACTION_ACCESSIBILITY_SETTINGS))
            "checkNotificationListenerPermission" ->
                result.success(isServiceOn("enabled_notification_listeners", NotificationVaultListener::class.java))
            "requestNotificationListenerPermission" -> result.success(open("android.settings.ACTION_NOTIFICATION_LISTENER_SETTINGS"))
            "checkDeviceAdminActive" -> result.success(isAdmin())
            "requestDeviceAdminPermission" -> result.success(
                open(
                    Intent(DevicePolicyManager.ACTION_ADD_DEVICE_ADMIN)
                        .putExtra(DevicePolicyManager.EXTRA_DEVICE_ADMIN, admin())
                        .putExtra(DevicePolicyManager.EXTRA_ADD_EXPLANATION, getString(R.string.device_admin_description)),
                ),
            )
            "lockScreen" -> {
                val active = isAdmin()
                if (active) getSystemService(DevicePolicyManager::class.java).lockNow()
                result.success(active)
            }
            // Reading the events of a whole day and the names of all apps takes a moment.
            "getUsageStats" -> inBackground(result) {
                apps.usageToday().filterValues { it >= 60_000L }.filterKeys { it != packageName }.map { (pkg, millis) ->
                    mapOf("packageName" to pkg, "appName" to apps.label(pkg), "usageMinutes" to (millis / 60_000L).toInt())
                }.sortedByDescending { it["usageMinutes"] as Int }
            }
            "getInstalledApps" -> inBackground(result) { apps.launchable() }
            "sendText" -> {
                val number = call.argument<String>("number").orEmpty().filter { it.isDigit() || it == '+' }
                val message = call.argument<String>("message").orEmpty()
                val intent = Intent(Intent.ACTION_SENDTO, Uri.parse("smsto:$number")).putExtra("sms_body", message)
                result.success(open(intent))
            }
            "shareText" -> {
                val send = Intent(Intent.ACTION_SEND).setType("text/plain")
                    .putExtra(Intent.EXTRA_SUBJECT, call.argument<String>("title"))
                    .putExtra(Intent.EXTRA_TEXT, call.argument<String>("text"))
                result.success(open(Intent.createChooser(send, call.argument<String>("title"))))
            }
            "setPrivateScreen" -> {
                val flag = WindowManager.LayoutParams.FLAG_SECURE
                if (call.argument<Boolean>("on") == true) window.addFlags(flag) else window.clearFlags(flag)
                result.success(true)
            }
            else -> result.notImplemented()
        }
    }

    private fun onNotificationCall(call: MethodCall, result: MethodChannel.Result) {
        val id = call.argument<Int>("id") ?: 0
        val title = call.argument<String>("title").orEmpty()
        val body = call.argument<String>("body").orEmpty()
        when (call.method) {
            "checkPermission" -> result.success(reminders.mayNotify())
            "requestPermission" -> askToNotify(result)
            "showInstantNotification" -> {
                reminders.show(id, title, body)
                result.success(reminders.mayNotify())
            }
            "scheduleDailyReminder" -> {
                reminders.set(Reminder(id, title, body, call.argument<Int>("hour") ?: 8, call.argument<Int>("minute") ?: 0))
                result.success(true)
            }
            "scheduleOnce" -> {
                reminders.set(Reminder(id, title, body, 0, 0, call.argument<Number>("at")?.toLong() ?: 0L))
                result.success(true)
            }
            "cancelReminder" -> {
                reminders.cancel(id)
                result.success(true)
            }
            "getVaultNotifications" -> result.success(
                vault.all().map { mapOf("packageName" to it.pkg, "appName" to it.app, "title" to it.title, "text" to it.text, "time" to it.time) },
            )
            "clearVaultNotifications" -> {
                vault.clear()
                result.success(true)
            }
            else -> result.notImplemented()
        }
    }

    private fun onSoundCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "play" -> {
                sounds.setVolumes(call.argument<Map<String, Double>>("volumes").orEmpty())
                sounds.start()
                result.success(true)
            }
            "stop" -> {
                sounds.stop()
                result.success(true)
            }
            else -> result.notImplemented()
        }
    }

    private fun askToNotify(result: MethodChannel.Result) {
        if (reminders.mayNotify() || Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            result.success(true)
            return
        }
        permissionAnswer?.success(false)
        permissionAnswer = result
        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), NOTIFY_REQUEST)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != NOTIFY_REQUEST) return
        permissionAnswer?.success(grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED)
        permissionAnswer = null
    }

    private fun inBackground(result: MethodChannel.Result, work: () -> Any) {
        thread {
            val answer = runCatching(work)
            runOnUiThread {
                answer.onSuccess(result::success).onFailure { result.error("FAILED", it.message, null) }
            }
        }
    }

    private fun open(action: String) = open(Intent(action))

    private fun open(intent: Intent): Boolean = try {
        startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        true
    } catch (_: ActivityNotFoundException) {
        false
    }

    private fun isServiceOn(setting: String, service: Class<*>): Boolean =
        Settings.Secure.getString(contentResolver, setting).orEmpty().split(':')
            .mapNotNull(ComponentName::unflattenFromString).any { it == ComponentName(this, service) }

    private fun admin() = ComponentName(this, AntiUninstallDeviceAdminReceiver::class.java)

    private fun isAdmin() = getSystemService(DevicePolicyManager::class.java).isAdminActive(admin())

    private companion object {
        const val NOTIFY_REQUEST = 101
    }
}
