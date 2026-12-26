package com.mindprotection.mind_protection.sound

import kotlin.math.PI
import kotlin.math.max
import kotlin.math.sin
import kotlin.random.Random

/**
 * Makes background sounds while they play, so that no sound files are needed. The output is
 * stereo, left and right in turn.
 */
class SoundMixer(private val rate: Int, seed: Long = 7L) {
    enum class Sound { RAIN, WAVES, FOREST, WHITE, BEAT }

    private val volume = FloatArray(Sound.entries.size)
    private val current = FloatArray(Sound.entries.size)
    private val random = Random(seed)
    private var brown = 0.0
    private var rainLow = 0.0
    private var windLow = 0.0
    private var drop = 0.0
    private var chirpLeft = 0
    private var chirpLength = 1
    private var chirpPitch = 0.0
    private var chirpPhase = 0.0
    private var frame = 0L

    fun setVolume(sound: Sound, value: Float) {
        volume[sound.ordinal] = value.coerceIn(0f, 1f)
    }

    fun isSilent(): Boolean = volume.all { it == 0f } && current.all { it < 0.0005f }

    fun fill(out: ShortArray) {
        for (i in 0 until out.size / 2) {
            // Volumes move slowly to the new value; a jump would be heard as a click.
            for (s in current.indices) current[s] += (volume[s] - current[s]) * 0.0004f
            val time = frame++ / rate.toDouble()
            val white = random.nextDouble() * 2 - 1
            brown = (brown + white * 0.02) * 0.998

            rainLow += (white - rainLow) * 0.35
            if (random.nextInt(rate / 14) == 0) drop = random.nextDouble() * 0.5
            drop *= 0.996
            val rain = (white - rainLow) * 0.35 + rainLow * 0.25 + white * drop * 0.5

            val swell = 0.5 + 0.5 * sin(2 * PI * time / 9.0)
            val waves = brown * 3.2 * (0.15 + 0.85 * swell * swell) + white * 0.05 * swell * swell * swell

            windLow += (white - windLow) * 0.03
            val forest = windLow * 0.8 * (0.6 + 0.4 * sin(2 * PI * time / 13.0)) + chirp()

            val shared = rain * level(Sound.RAIN) + waves * level(Sound.WAVES) +
                forest * level(Sound.FOREST) + white * 0.25 * level(Sound.WHITE)
            // Two tones that differ by 10 Hz: with headphones a slow beat is heard.
            val beat = 0.18 * level(Sound.BEAT)
            out[2 * i] = toSample(shared + beat * sin(2 * PI * 200.0 * time))
            out[2 * i + 1] = toSample(shared + beat * sin(2 * PI * 210.0 * time))
        }
    }

    private fun level(sound: Sound) = current[sound.ordinal].toDouble()

    private fun chirp(): Double {
        if (chirpLeft == 0) {
            if (random.nextInt(rate * 3) != 0) return 0.0
            chirpLength = rate / 12 + random.nextInt(rate / 10)
            chirpLeft = chirpLength
            chirpPitch = 2200.0 + random.nextDouble() * 1600
        }
        val part = 1 - chirpLeft / chirpLength.toDouble()
        chirpLeft--
        chirpPhase += 2 * PI * (chirpPitch + 500 * sin(part * PI * 3)) / rate
        return sin(chirpPhase) * sin(part * PI) * 0.12
    }

    private fun toSample(value: Double): Short =
        (max(-1.0, value.coerceAtMost(1.0)) * Short.MAX_VALUE * 0.9).toInt().toShort()
}
