package com.mindprotection.mind_protection.reminders

import android.Manifest
import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.NotificationCompat
import com.mindprotection.mind_protection.MainActivity
import com.mindprotection.mind_protection.R
import java.time.ZoneId

/** Sets the alarms. They are kept on the phone too, because Android forgets alarms on a restart. */
class ReminderScheduler(context: Context) {
    private val context = context.applicationContext
    private val prefs = this.context.getSharedPreferences("com.mindprotection.reminders", Context.MODE_PRIVATE)
    private val alarms = this.context.getSystemService(AlarmManager::class.java)

    fun all(): List<Reminder> = Reminder.decode(prefs.getString(KEY, null))

    fun set(reminder: Reminder) = synchronized(LOCK) {
        save(all().filter { it.id != reminder.id } + reminder)
        schedule(reminder)
    }

    fun cancel(id: Int) = synchronized(LOCK) {
        save(all().filter { it.id != id })
        alarms.cancel(alarmFor(id))
    }

    /** After a restart, an update or a change of the clock. */
    fun scheduleAll() = all().forEach(::schedule)

    fun fired(id: Int) {
        val reminder = all().firstOrNull { it.id == id } ?: return
        show(reminder.id, reminder.title, reminder.body)
        if (reminder.onceAt > 0L) cancel(id) else schedule(reminder)
    }

    fun mayNotify(): Boolean = Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
        context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED

    fun show(id: Int, title: String, body: String) {
        if (!mayNotify()) return
        val manager = context.getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL, context.getString(R.string.reminder_channel), NotificationManager.IMPORTANCE_HIGH),
            )
        }
        val open = PendingIntent.getActivity(
            context, id,
            Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        manager.notify(
            id,
            NotificationCompat.Builder(context, CHANNEL)
                .setSmallIcon(R.drawable.ic_shield)
                .setContentTitle(title).setContentText(body)
                .setStyle(NotificationCompat.BigTextStyle().bigText(body))
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setAutoCancel(true).setContentIntent(open).build(),
        )
    }

    private fun schedule(reminder: Reminder) {
        val time = reminder.next(System.currentTimeMillis(), ZoneId.systemDefault()) ?: return
        val alarm = alarmFor(reminder.id)
        val exact = Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarms.canScheduleExactAlarms()
        if (exact) {
            alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, time, alarm)
        } else {
            alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, time, alarm)
        }
    }

    private fun alarmFor(id: Int) = PendingIntent.getBroadcast(
        context, id, Intent(context, ReminderReceiver::class.java).putExtra(ReminderReceiver.ID, id),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun save(items: List<Reminder>) {
        prefs.edit().putString(KEY, Reminder.encode(items)).apply()
    }

    private companion object {
        const val KEY = "items"
        const val CHANNEL = "mindprotection_reminders"
        val LOCK = Any()
    }
}

class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        ReminderScheduler(context).fired(intent.getIntExtra(ID, 0))
    }

    companion object {
        const val ID = "id"
    }
}

class RestartReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val expected = setOf(
            Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED,
        )
        if (intent.action in expected) ReminderScheduler(context).scheduleAll()
    }
}
