package com.mindprotection.mind_protection.reminders

import org.json.JSONArray
import org.json.JSONObject
import java.time.Instant
import java.time.ZoneId

/** A message at a time of the day, or once at [onceAt]. */
data class Reminder(
    val id: Int,
    val title: String,
    val body: String,
    val hour: Int,
    val minute: Int,
    val onceAt: Long = 0L,
) {
    /**
     * The next moment after [now]. It is worked out from the calendar, so a reminder at 08:00
     * stays at 08:00 when the clocks change. Null when a single reminder has passed.
     */
    fun next(now: Long, zone: ZoneId): Long? {
        if (onceAt > 0L) return onceAt.takeIf { it > now }
        val today = Instant.ofEpochMilli(now).atZone(zone).toLocalDate()
        val first = today.atTime(hour, minute).atZone(zone).toInstant().toEpochMilli()
        if (first > now) return first
        return today.plusDays(1).atTime(hour, minute).atZone(zone).toInstant().toEpochMilli()
    }

    companion object {
        fun encode(items: List<Reminder>): String = JSONArray(items.map {
            JSONObject().put("id", it.id).put("title", it.title).put("body", it.body)
                .put("hour", it.hour).put("minute", it.minute).put("onceAt", it.onceAt)
        }).toString()

        fun decode(text: String?): List<Reminder> {
            val list = try { JSONArray(text ?: "[]") } catch (_: Exception) { return emptyList() }
            return (0 until list.length()).mapNotNull { list.optJSONObject(it) }.map {
                Reminder(
                    it.optInt("id"), it.optString("title"), it.optString("body"),
                    it.optInt("hour").coerceIn(0, 23), it.optInt("minute").coerceIn(0, 59), it.optLong("onceAt"),
                )
            }
        }
    }
}
