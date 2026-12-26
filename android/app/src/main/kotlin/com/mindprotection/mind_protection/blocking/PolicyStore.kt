package com.mindprotection.mind_protection.blocking

import android.content.Context
import android.content.SharedPreferences
import org.json.JSONArray
import org.json.JSONObject

/** Keeps the block policy, so that it survives when the app or the phone is closed. */
class PolicyStore(context: Context) {
    private val prefs: SharedPreferences =
        context.applicationContext.getSharedPreferences(FILE, Context.MODE_PRIVATE)

    fun read(): BlockPolicy = prefs.getString(KEY, null)?.let(::fromJson) ?: readOldSettings()

    fun write(policy: BlockPolicy) {
        prefs.edit().putString(KEY, toJson(policy)).remove(OLD_BLOCKED).remove(OLD_FOCUS).apply()
    }

    @Synchronized
    fun update(change: (BlockPolicy) -> BlockPolicy) = write(change(read()))

    fun onChange(listener: SharedPreferences.OnSharedPreferenceChangeListener) =
        prefs.registerOnSharedPreferenceChangeListener(listener)

    fun removeListener(listener: SharedPreferences.OnSharedPreferenceChangeListener) =
        prefs.unregisterOnSharedPreferenceChangeListener(listener)

    /** Versions before 1.1 kept one list, which was blocked at any time. */
    private fun readOldSettings(): BlockPolicy {
        val blocked = prefs.getStringSet(OLD_BLOCKED, null).orEmpty().toSet()
        return BlockPolicy(always = blocked, focusPackages = blocked)
    }

    companion object {
        const val FILE = "com.mindprotection.blocking"
        private const val KEY = "policy"
        private const val OLD_BLOCKED = "blocked_apps"
        private const val OLD_FOCUS = "focus_active"

        fun toJson(policy: BlockPolicy): String = JSONObject().apply {
            put("always", JSONArray(policy.always.sorted()))
            put("focusPackages", JSONArray(policy.focusPackages.sorted()))
            put("focusUntil", policy.focusUntil)
            put("focusTitle", policy.focusTitle)
            put("emergencyUntil", policy.emergencyUntil)
            put("adultFilter", policy.adultFilter)
            put("shortsFilter", policy.shortsFilter)
            put("blockedSites", JSONArray(policy.blockedSites.sorted()))
            put("limits", JSONObject(policy.limits.toMap()))
            put("schedules", JSONArray(policy.schedules.map { schedule ->
                JSONObject().apply {
                    put("id", schedule.id)
                    put("title", schedule.title)
                    put("start", schedule.startMinute)
                    put("end", schedule.endMinute)
                    put("days", JSONArray(schedule.days.sorted()))
                    put("packages", JSONArray(schedule.packages.sorted()))
                    put("enabled", schedule.enabled)
                }
            }))
        }.toString()

        fun fromJson(text: String): BlockPolicy {
            val json = try { JSONObject(text) } catch (_: Exception) { return BlockPolicy() }
            val limits = json.optJSONObject("limits") ?: JSONObject()
            val schedules = json.optJSONArray("schedules") ?: JSONArray()
            return BlockPolicy(
                always = json.strings("always"),
                focusPackages = json.strings("focusPackages"),
                focusUntil = json.optLong("focusUntil"),
                focusTitle = json.optString("focusTitle"),
                emergencyUntil = json.optLong("emergencyUntil"),
                adultFilter = json.optBoolean("adultFilter"),
                shortsFilter = json.optBoolean("shortsFilter"),
                blockedSites = json.strings("blockedSites"),
                limits = limits.keys().asSequence().associateWith { limits.optInt(it) }.filterValues { it > 0 },
                schedules = (0 until schedules.length()).mapNotNull { schedules.optJSONObject(it) }.map { item ->
                    val days = item.optJSONArray("days") ?: JSONArray()
                    BlockSchedule(
                        id = item.optString("id"),
                        title = item.optString("title"),
                        startMinute = item.optInt("start").coerceIn(0, 1439),
                        endMinute = item.optInt("end").coerceIn(0, 1440),
                        days = (0 until days.length()).map { days.optInt(it) }.filter { it in 1..7 }.toSet(),
                        packages = item.strings("packages"),
                        enabled = item.optBoolean("enabled"),
                    )
                },
            )
        }

        private fun JSONObject.strings(name: String): Set<String> {
            val list = optJSONArray(name) ?: return emptySet()
            return (0 until list.length()).map { list.optString(it) }.filter { it.isNotBlank() }.toSet()
        }
    }
}
