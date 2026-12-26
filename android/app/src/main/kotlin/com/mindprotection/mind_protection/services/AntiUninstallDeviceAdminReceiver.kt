package com.mindprotection.mind_protection.services

import android.app.admin.DeviceAdminReceiver
import android.content.Context
import android.content.Intent
import com.mindprotection.mind_protection.R
import com.mindprotection.mind_protection.blocking.PolicyStore

/**
 * As a device administrator the app can switch the screen off, and Android asks to remove that
 * right before the app can be uninstalled. The person who owns the phone can always do so.
 */
class AntiUninstallDeviceAdminReceiver : DeviceAdminReceiver() {
    override fun onDisableRequested(context: Context, intent: Intent): CharSequence? {
        val policy = PolicyStore(context).read()
        val now = System.currentTimeMillis()
        val running = policy.isFocusRunning(now) || policy.isEmergencyRunning(now)
        return if (running) context.getString(R.string.admin_disable_warning) else null
    }
}
