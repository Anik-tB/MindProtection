package com.mindprotection.mind_protection.blocking

/** One moment at which an app came to the screen or left it. */
data class UsageMoment(val pkg: String, val time: Long, val opened: Boolean, val screenOff: Boolean = false)

object UsageCounter {
    /**
     * Adds up how long each app was on the screen between [from] and [to]. An app that was already
     * open at [from] counts from there; an app that is still open counts until [to].
     */
    fun millisByApp(moments: List<UsageMoment>, from: Long, to: Long): Map<String, Long> {
        val totals = HashMap<String, Long>()
        val openSince = HashMap<String, Long>()
        val seen = HashSet<String>()
        fun close(pkg: String, at: Long) {
            val since = openSince.remove(pkg) ?: return
            if (at > since) totals[pkg] = (totals[pkg] ?: 0L) + (at - since)
        }
        for (moment in moments.sortedBy { it.time }) {
            if (moment.time < from || moment.time > to) continue
            when {
                moment.screenOff -> openSince.keys.toList().forEach { close(it, moment.time) }
                moment.opened -> {
                    // Only one app is in front: opening one closes the others.
                    openSince.keys.filter { it != moment.pkg }.forEach { close(it, moment.time) }
                    openSince.putIfAbsent(moment.pkg, moment.time)
                }
                moment.pkg in openSince -> close(moment.pkg, moment.time)
                // It left the screen, but was never seen coming: it was open before the start.
                moment.pkg !in seen && openSince.isEmpty() && totals.isEmpty() ->
                    totals[moment.pkg] = moment.time - from
            }
            if (!moment.screenOff) seen += moment.pkg
        }
        openSince.keys.toList().forEach { close(it, to) }
        return totals
    }
}
