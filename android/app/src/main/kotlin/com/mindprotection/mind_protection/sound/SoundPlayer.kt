package com.mindprotection.mind_protection.sound

import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import kotlin.concurrent.thread

/** Plays what [SoundMixer] makes. */
class SoundPlayer {
    private var mixer = SoundMixer(RATE)
    @Volatile private var running = false
    private var worker: Thread? = null

    @Synchronized
    fun setVolumes(volumes: Map<String, Double>) {
        for (sound in SoundMixer.Sound.entries) {
            mixer.setVolume(sound, (volumes[sound.name.lowercase()] ?: 0.0).toFloat())
        }
    }

    @Synchronized
    fun start() {
        if (running) return
        running = true
        val source = mixer
        worker = thread(name = "background-sound", isDaemon = true) { play(source) }
    }

    @Synchronized
    fun stop() {
        running = false
        worker?.join(500)
        worker = null
    }

    private fun play(source: SoundMixer) {
        val format = AudioFormat.Builder().setSampleRate(RATE).setEncoding(AudioFormat.ENCODING_PCM_16BIT)
            .setChannelMask(AudioFormat.CHANNEL_OUT_STEREO).build()
        val size = AudioTrack.getMinBufferSize(RATE, AudioFormat.CHANNEL_OUT_STEREO, AudioFormat.ENCODING_PCM_16BIT)
        val track = AudioTrack.Builder()
            .setAudioAttributes(
                AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC).build(),
            )
            .setAudioFormat(format).setBufferSizeInBytes(maxOf(size, 16_384)).build()
        try {
            track.play()
            val part = ShortArray(4096)
            while (running) {
                source.fill(part)
                if (track.write(part, 0, part.size) < 0) break
            }
        } finally {
            track.release()
        }
    }

    private companion object {
        const val RATE = 32_000
    }
}
