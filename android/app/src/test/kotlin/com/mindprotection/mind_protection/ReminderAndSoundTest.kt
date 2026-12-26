package com.mindprotection.mind_protection

import com.mindprotection.mind_protection.reminders.Reminder
import com.mindprotection.mind_protection.sound.SoundMixer
import java.time.LocalDateTime
import java.time.ZoneId
import kotlin.math.abs
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ReminderAndSoundTest {
    @Test fun `broken saved reminders do not stop the app`() {
        assertEquals(emptyList<Reminder>(), Reminder.decode(null))
        assertEquals(emptyList<Reminder>(), Reminder.decode("{oops"))
    }

    @Test fun `a reminder keeps its hour when the clocks change`() {
        val zone = ZoneId.of("Europe/Berlin")
        val morning = Reminder(1, "a | b", "text", 8, 0)
        fun at(day: Int) = LocalDateTime.of(2026, 3, day, 8, 0).atZone(zone).toInstant().toEpochMilli()
        assertEquals(at(29), morning.next(at(28), zone)) // 23 hours later
        assertEquals(at(28), morning.next(at(28) - 1, zone))
        assertEquals(null, morning.copy(onceAt = 5).next(6, zone))
        assertEquals(listOf(morning), Reminder.decode(Reminder.encode(listOf(morning))))
    }

    @Test fun `each sound is heard, and nothing plays at volume zero`() {
        for (sound in SoundMixer.Sound.entries) {
            val mixer = SoundMixer(8000)
            val out = ShortArray(16000)
            mixer.fill(out)
            assertTrue(out.all { it.toInt() == 0 })
            mixer.setVolume(sound, 1f)
            repeat(4) { mixer.fill(out) }
            val mean = out.map { abs(it.toInt()) }.average()
            assertTrue("$sound is too quiet: $mean", mean > 100)
            assertTrue("$sound is distorted", out.count { abs(it.toInt()) >= 29490 } < out.size / 100)
            assertFalse(mixer.isSilent())
            mixer.setVolume(sound, 0f)
            repeat(4) { mixer.fill(out) }
            assertTrue(mixer.isSilent())
        }
    }
}
