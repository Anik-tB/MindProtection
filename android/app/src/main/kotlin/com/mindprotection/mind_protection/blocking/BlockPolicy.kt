package com.mindprotection.mind_protection.blocking

import java.time.Instant
import java.time.ZoneId

/** A time window in which [packages] stay closed. Days are 1 (Monday) to 7 (Sunday). */
data class BlockSchedule(
    val id: String,
    val title: String,
    val startMinute: Int,
    val endMinute: Int,
    val days: Set<Int>,
    val packages: Set<String>,
    val enabled: Boolean,
) {
    /**
     * The minute of the day at which the running window ends, or null when the window is not
     * running. A window that ends before it starts runs past midnight and belongs to the day on
     * which it started.
     */
    fun runningUntil(day: Int, minute: Int): Int? {
        if (!enabled || startMinute == endMinute) return null
        if (startMinute < endMinute) {
            return if (day in days && minute in startMinute until endMinute) endMinute else null
        }
        val previousDay = if (day == 1) 7 else day - 1
        val startedToday = day in days && minute >= startMinute
        val startedYesterday = previousDay in days && minute < endMinute
        return if (startedToday || startedYesterday) endMinute else null
    }
}

enum class BlockKind { EMERGENCY, FOCUS, SCHEDULE, LIMIT, ALWAYS }

data class BlockReason(
    val kind: BlockKind,
    val title: String,
    /** When the block ends, in milliseconds since 1970, or null when it has no end. */
    val until: Long?,
)

/** Everything the blocker has to know. It holds no Android types, so it can be tested alone. */
data class BlockPolicy(
    val always: Set<String> = emptySet(),
    val focusPackages: Set<String> = emptySet(),
    val focusUntil: Long = 0L,
    val focusTitle: String = "",
    val emergencyUntil: Long = 0L,
    val schedules: List<BlockSchedule> = emptyList(),
    val limits: Map<String, Int> = emptyMap(),
    val adultFilter: Boolean = false,
    val shortsFilter: Boolean = false,
    val blockedSites: Set<String> = emptySet(),
) {
    fun isFocusRunning(now: Long) = focusUntil > now
    fun isEmergencyRunning(now: Long) = emergencyUntil > now

    /**
     * Decides if [pkg] has to stay closed at [now]. Apps in [neverBlocked] (this app, the home
     * screen, the phone and the system settings) are always free, so that a block can never keep
     * anybody from making a call or from switching the blocker off.
     */
    fun reasonFor(
        pkg: String,
        now: Long,
        zone: ZoneId,
        neverBlocked: Set<String>,
        minutesUsedToday: (String) -> Int,
    ): BlockReason? {
        if (pkg in neverBlocked) return null
        if (isEmergencyRunning(now)) {
            return BlockReason(BlockKind.EMERGENCY, "Emergency shield", emergencyUntil)
        }
        if (isFocusRunning(now) && pkg in focusPackages) {
            return BlockReason(BlockKind.FOCUS, focusTitle.ifBlank { "Focus session" }, focusUntil)
        }
        val local = Instant.ofEpochMilli(now).atZone(zone)
        val minute = local.hour * 60 + local.minute
        for (schedule in schedules) {
            if (pkg !in schedule.packages) continue
            val end = schedule.runningUntil(local.dayOfWeek.value, minute) ?: continue
            var endTime = local.toLocalDate().atTime(end / 60 % 24, end % 60).atZone(zone)
            if (!endTime.isAfter(local)) endTime = endTime.plusDays(1)
            return BlockReason(BlockKind.SCHEDULE, schedule.title, endTime.toInstant().toEpochMilli())
        }
        if (pkg in always) return BlockReason(BlockKind.ALWAYS, "Always blocked", null)
        val limit = limits[pkg]
        if (limit != null && minutesUsedToday(pkg) >= limit) {
            val midnight = local.toLocalDate().plusDays(1).atStartOfDay(zone)
            return BlockReason(BlockKind.LIMIT, "Daily limit of $limit min", midnight.toInstant().toEpochMilli())
        }
        return null
    }

    /** True when notifications of [pkg] should wait in the vault. */
    fun silences(
        pkg: String,
        now: Long,
        zone: ZoneId,
        neverBlocked: Set<String>,
        minutesUsedToday: (String) -> Int,
    ): Boolean {
        val reason = reasonFor(pkg, now, zone, neverBlocked, minutesUsedToday) ?: return false
        // The shield closes every app, but a message may still be important: only the apps that
        // were chosen for blocking are silenced.
        return reason.kind != BlockKind.EMERGENCY || pkg in always || pkg in focusPackages
    }
}
