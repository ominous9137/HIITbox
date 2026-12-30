package app.hiitbox.timer

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.os.Build

/**
 * Vraagt Android om andere apps stiller te zetten. Android regelt dat zelf voor
 * hun muziek; onze eigen signalen blijven even luid.
 */
class MusicFocus(context: Context) {
    private val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager

    // Voor Android 8 bestaat deze vraag niet. Daar speelt de muziek gewoon door.
    private val request =
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) null
        else AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK)
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()
            )
            .build()

    /** Geeft terug of het gelukt is. */
    fun duck(): Boolean {
        if (request == null || Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        return audio.requestAudioFocus(request) == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
    }

    fun release(): Boolean {
        if (request == null || Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        return audio.abandonAudioFocusRequest(request) == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
    }
}
