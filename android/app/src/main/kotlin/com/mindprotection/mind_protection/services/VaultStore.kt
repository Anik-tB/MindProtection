package com.mindprotection.mind_protection.services

import android.content.Context
import com.mindprotection.mind_protection.blocking.PolicyStore
import org.json.JSONArray
import org.json.JSONObject

data class VaultItem(val pkg: String, val app: String, val title: String, val text: String, val time: Long)

/** The notifications that were held back. Only the newest ones are kept. */
class VaultStore(context: Context) {
    private val prefs = context.applicationContext.getSharedPreferences(FILE, Context.MODE_PRIVATE)
    private val old = context.applicationContext.getSharedPreferences(PolicyStore.FILE, Context.MODE_PRIVATE)

    fun add(item: VaultItem) = synchronized(LOCK) { save((listOf(item) + all()).take(MAX_ITEMS)) }

    fun clear() = synchronized(LOCK) {
        old.edit().remove(OLD_KEY).apply()
        prefs.edit().remove(KEY).apply()
    }

    fun all(): List<VaultItem> = synchronized(LOCK) { decode(prefs.getString(KEY, null)) }

    private fun save(items: List<VaultItem>) {
        prefs.edit().putString(KEY, encode(items)).apply()
    }

    companion object {
        private const val FILE = "com.mindprotection.vault"
        private const val KEY = "items"
        private const val OLD_KEY = "vault_notifications"
        private const val MAX_ITEMS = 200
        private val LOCK = Any()

        fun encode(items: List<VaultItem>): String = JSONArray(items.map {
            JSONObject().put("pkg", it.pkg).put("app", it.app).put("title", it.title).put("text", it.text).put("time", it.time)
        }).toString()

        fun decode(text: String?): List<VaultItem> {
            val list = try { JSONArray(text ?: "[]") } catch (_: Exception) { return emptyList() }
            return (0 until list.length()).mapNotNull { list.optJSONObject(it) }.map {
                VaultItem(it.optString("pkg"), it.optString("app"), it.optString("title"), it.optString("text"), it.optLong("time"))
            }
        }
    }
}
