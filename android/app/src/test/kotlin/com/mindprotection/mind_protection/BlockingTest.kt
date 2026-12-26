package com.mindprotection.mind_protection

import com.mindprotection.mind_protection.blocking.BlockKind
import com.mindprotection.mind_protection.blocking.BlockPolicy
import com.mindprotection.mind_protection.blocking.BlockSchedule
import com.mindprotection.mind_protection.blocking.SiteFilter
import com.mindprotection.mind_protection.blocking.UsageCounter
import com.mindprotection.mind_protection.blocking.UsageMoment
import java.time.LocalDateTime
import java.time.ZoneId
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class BlockingTest {
    private val zone = ZoneId.of("Asia/Dhaka")
    private fun at(day: Int, hour: Int, minute: Int = 0) =
        LocalDateTime.of(2026, 12, day, hour, minute).atZone(zone).toInstant().toEpochMilli()

    private fun BlockPolicy.reason(pkg: String, now: Long, used: Int = 0) =
        reasonFor(pkg, now, zone, setOf("phone"), { used })

    @Test fun `a schedule past midnight belongs to the day it starts on`() {
        // 27 December 2026 is a Sunday.
        val night = BlockSchedule("1", "Night", 22 * 60, 6 * 60, setOf(7), setOf("a"), true)
        val policy = BlockPolicy(schedules = listOf(night))
        assertEquals(at(28, 6), policy.reason("a", at(27, 23))!!.until)
        assertEquals(at(28, 6), policy.reason("a", at(28, 5))!!.until)
        assertNull(policy.reason("a", at(27, 5)))
        assertNull(policy.reason("a", at(28, 6)))
        assertNull(policy.reason("b", at(27, 23)))
        assertNull(policy.copy(schedules = listOf(night.copy(enabled = false))).reason("a", at(27, 23)))
    }

    @Test fun `a focus block ends by itself`() {
        val policy = BlockPolicy(focusPackages = setOf("a"), focusUntil = at(27, 10))
        assertEquals(BlockKind.FOCUS, policy.reason("a", at(27, 9, 59))!!.kind)
        assertNull(policy.reason("a", at(27, 10)))
    }

    @Test fun `a daily limit holds until midnight`() {
        val policy = BlockPolicy(limits = mapOf("a" to 30))
        assertNull(policy.reason("a", at(27, 12), used = 29))
        assertEquals(at(28, 0), policy.reason("a", at(27, 12), used = 30)!!.until)
    }

    @Test fun `the phone always stays open and messages are not hidden by the shield`() {
        val policy = BlockPolicy(always = setOf("phone", "game"), emergencyUntil = at(27, 13))
        assertNull(policy.reason("phone", at(27, 12)))
        assertEquals(BlockKind.EMERGENCY, policy.reason("chat", at(27, 12))!!.kind)
        assertFalse(policy.silences("chat", at(27, 12), zone, emptySet()) { 0 })
        assertTrue(policy.silences("game", at(27, 12), zone, emptySet()) { 0 })
    }

    @Test fun `sites are matched by their name and not by a part of it`() {
        val sites = setOf("example.com")
        assertTrue(SiteFilter.isBlocked("https://www.example.com/a?b", false, sites))
        assertTrue(SiteFilter.isBlocked("news.example.com", false, sites))
        assertFalse(SiteFilter.isBlocked("notexample.com", false, sites))
        assertFalse(SiteFilter.isBlocked("example.com.org", false, sites))
        assertFalse(SiteFilter.isBlocked("how to block example.com", false, sites))
        assertTrue(SiteFilter.isBlocked("beeg.com", true, emptySet()))
        assertTrue(SiteFilter.isBlocked("some.xxx", true, emptySet()))
        for (fine in listOf("beegfs.io", "essex.ac.uk", "wikipedia.org", "sussex.gov")) {
            assertFalse(fine, SiteFilter.isBlocked(fine, true, emptySet()))
        }
    }

    @Test fun `time counts from the start of the day and stops with the screen`() {
        fun open(pkg: String, time: Long) = UsageMoment(pkg, time, true)
        fun left(pkg: String, time: Long) = UsageMoment(pkg, time, false)
        assertEquals(mapOf("a" to 50L), UsageCounter.millisByApp(listOf(left("a", 150)), 100, 200))
        assertEquals(mapOf("a" to 60L), UsageCounter.millisByApp(listOf(open("a", 140)), 100, 200))
        assertEquals(
            mapOf("a" to 20L, "b" to 30L),
            UsageCounter.millisByApp(listOf(open("a", 100), open("b", 120), left("a", 121), UsageMoment("", 150, false, true)), 100, 200),
        )
    }
}
