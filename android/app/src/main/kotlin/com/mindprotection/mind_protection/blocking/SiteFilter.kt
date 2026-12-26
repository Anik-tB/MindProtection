package com.mindprotection.mind_protection.blocking

/** Looks at the text of a browser's address bar and tells if the site is blocked. */
object SiteFilter {
    /** Browsers and the id of the view that shows the address. */
    val addressBars: Map<String, List<String>> = mapOf(
        "com.android.chrome" to listOf("url_bar"),
        "com.chrome.beta" to listOf("url_bar"),
        "com.brave.browser" to listOf("url_bar"),
        "com.microsoft.emmx" to listOf("url_bar"),
        "com.vivaldi.browser" to listOf("url_bar"),
        "com.kiwibrowser.browser" to listOf("url_bar"),
        "com.sec.android.app.sbrowser" to listOf("location_bar_edit_text"),
        "org.mozilla.firefox" to listOf("mozac_browser_toolbar_url_view", "ADDRESSBAR_URL_BOX"),
        "org.mozilla.focus" to listOf("mozac_browser_toolbar_url_view"),
        "com.opera.browser" to listOf("url_field"),
        "com.opera.mini.native" to listOf("url_field"),
        "com.duckduckgo.mobile.android" to listOf("omnibarTextInput"),
    )

    /** Parts that do not appear in the names of ordinary sites. */
    private val adultNameParts = listOf(
        "porn", "xvideo", "xnxx", "xhamster", "hentai", "redtube", "brazzers", "chaturbate",
        "stripchat", "bongacams", "livejasmin", "spankbang", "rule34", "onlyfans", "nhentai",
        "eporner", "tnaflix", "motherless", "youjizz",
    )
    /** Names that are also part of ordinary words. */
    private val adultHosts = setOf("beeg.com")
    private val adultEndings = listOf(".xxx", ".porn", ".adult", ".sex")

    /** Returns the host of an address such as "https://www.example.com/a", or null for a search. */
    fun hostOf(address: String): String? {
        val text = address.trim().lowercase()
        if (text.isEmpty() || text.any { it.isWhitespace() }) return null
        val host = text.substringAfter("://")
            .substringBefore('/').substringBefore('?').substringBefore('#')
            .substringAfterLast('@').substringBefore(':')
            .trim('.').removePrefix("www.").removePrefix("m.")
        val ending = host.substringAfterLast('.', "")
        return host.takeIf { ending.length >= 2 && ending.all(Char::isLetter) }
    }

    fun isAdult(host: String): Boolean =
        isListed(host, adultHosts) || adultEndings.any { host.endsWith(it) } || adultNameParts.any { it in host }

    fun isListed(host: String, sites: Set<String>): Boolean =
        sites.any { site -> host == site || host.endsWith(".$site") }

    fun isBlocked(address: String, adultFilter: Boolean, sites: Set<String>): Boolean {
        val host = hostOf(address) ?: return false
        return (adultFilter && isAdult(host)) || isListed(host, sites)
    }
}

/** Finds the players for endless short videos inside apps that also have other uses. */
object ShortsFilter {
    val playerViews: Map<String, List<String>> = mapOf(
        "com.google.android.youtube" to listOf("reel_player_page_container", "reel_recycler", "reel_watch_player"),
        "com.instagram.android" to listOf("clips_viewer_view_pager", "clips_video_container"),
        "com.facebook.katana" to listOf("fb_shorts_viewer_fragment"),
        "com.snapchat.android" to listOf("spotlight_view_pager"),
    )
    /** Apps that show nothing but short videos. */
    val wholeApps = setOf("com.zhiliaoapp.musically", "com.ss.android.ugc.trill")
}
