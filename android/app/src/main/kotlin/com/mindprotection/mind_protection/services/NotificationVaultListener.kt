package com.mindprotection.mind_protection.services

import android.app.Notification
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import com.mindprotection.mind_protection.blocking.DeviceApps
import com.mindprotection.mind_protection.blocking.PolicyStore
import java.time.ZoneId

/** Moves notifications of blocked apps into the vault, where they can be read later. */
class NotificationVaultListener : NotificationListenerService() {

    override fun onNotificationPosted(sbn: StatusBarNotification) {
        val pkg = sbn.packageName ?: return
        val notification = sbn.notification ?: return
        if (sbn.isOngoing || !sbn.isClearable || notification.category in ALWAYS_SHOWN) return
        val apps = DeviceApps(this)
        val usage by lazy { apps.usageToday() }
        val silenced = PolicyStore(this).read().silences(
            pkg, System.currentTimeMillis(), ZoneId.systemDefault(), apps.neverBlocked(),
        ) { ((usage[it] ?: 0L) / 60_000L).toInt() }
        if (!silenced) return
        cancelNotification(sbn.key)
        // The summary of a group repeats what its single notifications say.
        if (notification.flags and Notification.FLAG_GROUP_SUMMARY != 0) return
        VaultStore(this).add(
            VaultItem(
                pkg = pkg,
                app = apps.label(pkg),
                title = notification.extras.getCharSequence(Notification.EXTRA_TITLE)?.toString().orEmpty(),
                text = notification.extras.getCharSequence(Notification.EXTRA_TEXT)?.toString().orEmpty(),
                time = sbn.postTime,
            ),
        )
    }

    private companion object {
        /** Somebody is calling, or an alarm rings: that must never wait. */
        val ALWAYS_SHOWN = setOf(
            Notification.CATEGORY_CALL, Notification.CATEGORY_ALARM, Notification.CATEGORY_NAVIGATION,
            Notification.CATEGORY_REMINDER, Notification.CATEGORY_EVENT,
        )
    }
}
