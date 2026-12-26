package com.mindprotection.mind_protection.services

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.content.SharedPreferences
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.view.accessibility.AccessibilityEvent
import com.mindprotection.mind_protection.BlockerOverlayActivity
import com.mindprotection.mind_protection.blocking.BlockKind
import com.mindprotection.mind_protection.blocking.BlockPolicy
import com.mindprotection.mind_protection.blocking.BlockReason
import com.mindprotection.mind_protection.blocking.DeviceApps
import com.mindprotection.mind_protection.blocking.PolicyStore
import com.mindprotection.mind_protection.blocking.ShortsFilter
import com.mindprotection.mind_protection.blocking.SiteFilter
import java.time.ZoneId

/**
 * Closes blocked apps. It reads the name of the app in front, the address bar of a browser when
 * the site filter is on, and the ids of the short video players when that filter is on. Nothing
 * that it reads is stored or sent.
 */
class AppBlockingAccessibilityService : AccessibilityService() {
    private lateinit var store: PolicyStore
    private lateinit var apps: DeviceApps
    private val handler = Handler(Looper.getMainLooper())

    private var policy = BlockPolicy()
    private var neverBlocked: Set<String> = emptySet()
    private var inFront = ""
    private var usage: Map<String, Long> = emptyMap()
    private var usageReadAt = 0L
    private var lastContentCheck = 0L
    private var lastBlockedAt = 0L
    private var lastBlocked = ""

    private val onPolicyChange = SharedPreferences.OnSharedPreferenceChangeListener { _, _ ->
        policy = store.read()
        checkAppInFront()
    }

    /** A limit or a schedule can begin while an app is open, so look again from time to time. */
    private val recheck = object : Runnable {
        override fun run() {
            checkAppInFront()
            handler.postDelayed(this, RECHECK_MS)
        }
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        store = PolicyStore(this)
        apps = DeviceApps(this)
        policy = store.read()
        neverBlocked = apps.neverBlocked()
        store.onChange(onPolicyChange)
        handler.postDelayed(recheck, RECHECK_MS)
    }

    override fun onDestroy() {
        handler.removeCallbacks(recheck)
        if (::store.isInitialized) store.removeListener(onPolicyChange)
        super.onDestroy()
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent) {
        if (!::store.isInitialized) return
        val pkg = event.packageName?.toString() ?: return
        when (event.eventType) {
            AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED -> {
                if (pkg != inFront) neverBlocked = apps.neverBlocked()
                // A keyboard or the notification shade lies over an app, it does not replace it.
                if (pkg == "com.android.systemui") return
                inFront = pkg
                if (!checkAppInFront()) checkContent(pkg)
            }
            AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED -> checkContent(pkg)
        }
    }

    private fun minutesUsed(pkg: String): Int {
        val now = SystemClock.elapsedRealtime()
        if (usageReadAt == 0L || now - usageReadAt > USAGE_MAX_AGE_MS) {
            usage = apps.usageToday()
            usageReadAt = now
        }
        return ((usage[pkg] ?: 0L) / 60_000L).toInt()
    }

    private fun checkAppInFront(): Boolean {
        val pkg = inFront
        if (pkg.isEmpty()) return false
        val reason = policy.reasonFor(
            pkg, System.currentTimeMillis(), ZoneId.systemDefault(), neverBlocked, ::minutesUsed,
        ) ?: return false
        close(pkg, reason)
        return true
    }

    private fun checkContent(pkg: String) {
        val bars = SiteFilter.addressBars[pkg].takeIf { policy.adultFilter || policy.blockedSites.isNotEmpty() }
        val players = ShortsFilter.playerViews[pkg].takeIf { policy.shortsFilter }
        val wholeApp = policy.shortsFilter && pkg in ShortsFilter.wholeApps
        if (bars == null && players == null && !wholeApp) return
        val now = SystemClock.elapsedRealtime()
        if (now - lastContentCheck < CONTENT_PAUSE_MS) return
        lastContentCheck = now

        if (wholeApp) {
            close(pkg, BlockReason(BlockKind.ALWAYS, "Short videos are blocked", null))
            return
        }
        val root = rootInActiveWindow ?: return
        if (root.packageName?.toString() != pkg) return
        val blockedSite = bars.orEmpty().any { id ->
            root.findAccessibilityNodeInfosByViewId("$pkg:id/$id").any { node ->
                !node.isFocused && SiteFilter.isBlocked(node.text?.toString().orEmpty(), policy.adultFilter, policy.blockedSites)
            }
        }
        if (blockedSite) {
            close(pkg, BlockReason(BlockKind.ALWAYS, "This site is blocked", null), leave = false)
            return
        }
        val playsShorts = players.orEmpty().any { id ->
            root.findAccessibilityNodeInfosByViewId("$pkg:id/$id").any { it.isVisibleToUser }
        }
        if (playsShorts) close(pkg, BlockReason(BlockKind.ALWAYS, "Short videos are blocked", null), leave = false)
    }

    /** Shows the block page. [leave] is false when only one page of the app is blocked. */
    private fun close(pkg: String, reason: BlockReason, leave: Boolean = true) {
        val now = SystemClock.elapsedRealtime()
        if (pkg == lastBlocked && now - lastBlockedAt < REPEAT_PAUSE_MS) return
        lastBlocked = pkg
        lastBlockedAt = now
        if (leave) performGlobalAction(GLOBAL_ACTION_HOME) else performGlobalAction(GLOBAL_ACTION_BACK)
        startActivity(
            Intent(this, BlockerOverlayActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                .putExtra(BlockerOverlayActivity.APP_NAME, apps.label(pkg))
                .putExtra(BlockerOverlayActivity.REASON, reason.title)
                .putExtra(BlockerOverlayActivity.UNTIL, reason.until ?: 0L),
        )
    }

    override fun onInterrupt() = Unit

    private companion object {
        const val RECHECK_MS = 15_000L
        const val USAGE_MAX_AGE_MS = 20_000L
        const val CONTENT_PAUSE_MS = 400L
        const val REPEAT_PAUSE_MS = 1_500L
    }
}
