package com.entrenaOp.entrenaop

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.SystemClock
import org.json.JSONObject

/** El reloj de Android sigue los límites programados aunque Flutter se suspenda. */
internal class ToolClockService : Service() {
    private data class Event(val at: Long, val phase: String?, val cue: String?)

    private class Run(json: JSONObject) {
        val label = json.getString("label")
        val stopwatch = json.getString("mode") == "stopwatch"
        val total = json.getLong("total")
        val startedAt = SystemClock.elapsedRealtime() - json.getLong("elapsed")
        var sound = json.getBoolean("sound")
        var haptics = json.getBoolean("haptics")
        var background = false
        val events = json.getJSONArray("events").let { array ->
            List(array.length()) { index ->
                val item = array.getJSONObject(index)
                Event(item.getLong("at"), item.optString("phase").takeUnless { it == "null" || it.isEmpty() },
                    item.optString("cue").takeUnless { it == "null" || it.isEmpty() })
            }
        }

        fun elapsed(): Long = (SystemClock.elapsedRealtime() - startedAt).coerceAtLeast(0)
            .let { if (stopwatch) it else it.coerceAtMost(total) }
    }

    private val handler = Handler(Looper.getMainLooper())
    private val manager by lazy { getSystemService(NotificationManager::class.java) }
    private val vibration by lazy { WorkoutVibration(this) }
    private var wakeLock: PowerManager.WakeLock? = null
    private var player: MediaPlayer? = null
    private var eventIndex = -1
    private var run: Run? = null
    private val tick = Runnable { advance() }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        serviceStarted = true
        handler.removeCallbacks(tick)
        releaseWakeLock()
        val current = active ?: kotlin.run {
            // Una pausa inmediata puede llegar antes de que arranque el servicio.
            createChannel()
            val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) Notification.Builder(this, CHANNEL)
            else @Suppress("DEPRECATION") Notification.Builder(this)
            startForeground(ID, builder.setSmallIcon(android.R.drawable.ic_menu_recent_history)
                .setContentTitle("Reloj").build())
            stopForeground(STOP_FOREGROUND_REMOVE)
            stopSelf(startId)
            return START_NOT_STICKY
        }
        run = current
        val elapsed = current.elapsed()
        eventIndex = current.events.indexOfLast { it.at <= elapsed }
        createChannel()
        startForeground(ID, notification(current, elapsed))
        if (!current.stopwatch) {
            val remaining = current.total - elapsed
            if (remaining > 0) {
                // El bloqueo parcial dura únicamente mientras quedan fases por avisar.
                wakeLock = getSystemService(PowerManager::class.java)
                    .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "EntrenaOP:ToolClock")
                    .apply { acquire(remaining + 1000L) }
            }
            schedule(current, elapsed)
        }
        return START_NOT_STICKY
    }

    private fun schedule(current: Run, elapsed: Long) {
        val next = current.events.getOrNull(eventIndex + 1)
        if (next != null) handler.postDelayed(tick, (next.at - elapsed).coerceAtLeast(1))
        else if (!current.stopwatch) finish(current)
    }

    private fun advance() {
        val current = run ?: return
        if (active !== current) return
        val elapsed = current.elapsed()
        val previous = eventIndex
        eventIndex = current.events.indexOfLast { it.at <= elapsed }
        if (eventIndex > previous) {
            val events = current.events.subList(previous + 1, eventIndex + 1)
            val latest = events.last()
            if (current.background && SystemClock.elapsedRealtime() - current.startedAt - latest.at < 1000L) {
                latest.cue?.let { signal(current, it) }
            }
            if (events.any { it.phase != null } && elapsed < current.total) {
                runCatching { manager.notify(ID, notification(current, elapsed)) }
            }
        }
        schedule(current, elapsed)
    }

    private fun signal(current: Run, cue: String) {
        if (current.haptics && vibration.notificationsEnabled()) runCatching { vibration.signal(cue) }
        if (!current.sound) return
        val sound = when (cue) {
            "preparationTick" -> "preparation"
            "workStarted" -> "start"
            "halfway" -> "halfway"
            else -> "finish"
        }
        runCatching {
            player?.release()
            player = MediaPlayer().apply {
                setAudioAttributes(AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build())
                assets.openFd("flutter_assets/assets/audio/workout/$sound.wav").use {
                    setDataSource(it.fileDescriptor, it.startOffset, it.length)
                }
                prepare()
                start()
            }
        }
    }

    private fun createChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(NotificationChannel(CHANNEL, "Reloj en curso", NotificationManager.IMPORTANCE_LOW)
                .apply { setShowBadge(false) })
        }
    }

    private fun notification(current: Run, elapsed: Long, finished: Boolean = false): Notification {
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) Notification.Builder(this, CHANNEL)
        else @Suppress("DEPRECATION") Notification.Builder(this)
        val open = PendingIntent.getActivity(this, ID,
            Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        val phase = current.events.lastOrNull { it.at <= elapsed && it.phase != null }?.phase
        builder.setSmallIcon(android.R.drawable.ic_menu_recent_history)
            .setContentTitle(current.label)
            .setContentText(if (finished) "Terminado" else phase ?: "En marcha")
            .setContentIntent(open)
            .setColor(Color.rgb(255, 90, 31))
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setOnlyAlertOnce(true)
            .setOngoing(!finished)
            .setShowWhen(!finished)
            .setPriority(Notification.PRIORITY_LOW)
        if (!finished) {
            val now = System.currentTimeMillis()
            val boundary = current.events.firstOrNull { it.at > elapsed && it.phase != null }?.at ?: current.total
            builder.setWhen(if (current.stopwatch) now - elapsed else now + boundary - elapsed)
                .setUsesChronometer(true)
                .setChronometerCountDown(!current.stopwatch)
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            builder.setTimeoutAfter(60_000L)
        }
        return builder.build()
    }

    private fun finish(current: Run) {
        handler.removeCallbacks(tick)
        releaseWakeLock()
        stopForeground(STOP_FOREGROUND_REMOVE)
        if (current.background) runCatching { manager.notify(ID, notification(current, current.total, true)) }
        // Deja acabar el último tono antes de liberar el reproductor.
        handler.postDelayed({ if (run === current) stopSelf() }, 1000L)
    }

    private fun releaseWakeLock() {
        wakeLock?.let { if (it.isHeld) it.release() }
        wakeLock = null
    }

    override fun onDestroy() {
        serviceStarted = false
        handler.removeCallbacksAndMessages(null)
        releaseWakeLock()
        player?.release()
        super.onDestroy()
    }

    companion object {
        private const val CHANNEL = "tool_clock_running"
        private const val ID = 7321
        private var active: Run? = null
        private var serviceStarted = false

        fun start(context: Context, data: String) {
            active = Run(JSONObject(data))
            val intent = Intent(context, ToolClockService::class.java)
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) context.startForegroundService(intent)
                else context.startService(intent)
            } catch (error: Exception) {
                active = null
                throw error
            }
        }

        fun background(sound: Boolean, haptics: Boolean) {
            active?.apply { this.sound = sound; this.haptics = haptics; background = true }
        }

        fun foreground(): Long? = active?.let { it.background = false; it.elapsed() }

        fun clear(context: Context) {
            active = null
            // Si el arranque está en cola, onStartCommand completa primero la promoción obligatoria.
            if (serviceStarted) context.stopService(Intent(context, ToolClockService::class.java))
            context.getSystemService(NotificationManager::class.java).cancel(ID)
        }
    }
}
