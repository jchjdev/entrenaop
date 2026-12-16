package com.entrenaOp.entrenaop

import android.annotation.SuppressLint
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build

internal class StudentNoticeNotifications(private val context: Context) {
    private val manager = context.getSystemService(NotificationManager::class.java)
    private val alertsChannel get() = context.getString(R.string.student_alerts_channel_id)

    fun createChannels() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        manager.createNotificationChannels(
            listOf(
                NotificationChannel(
                    alertsChannel, "Avisos de EntrenaOP", NotificationManager.IMPORTANCE_DEFAULT,
                ).apply { setShowBadge(true) },
                NotificationChannel(
                    BADGE_CHANNEL, "Avisos pendientes", NotificationManager.IMPORTANCE_LOW,
                ).apply { setShowBadge(true) },
            ),
        )
    }

    @SuppressLint("MissingPermission")
    fun syncBadge(count: Int) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val active = manager.activeNotifications.firstOrNull { it.tag == STUDENT_TAG }
        if (count == 0) {
            active?.let { manager.cancel(it.tag, it.id) }
            return
        }
        if (!manager.areNotificationsEnabled() ||
            manager.getNotificationChannel(alertsChannel)?.importance == NotificationManager.IMPORTANCE_NONE ||
            active?.notification?.number == count
        ) return

        // Si hay una push, su acción sigue abriendo el aviso exacto. Sin push
        // activa, el resumen silencioso permite que Android muestre el globo.
        val builder = active?.let { Notification.Builder.recoverBuilder(context, it.notification) }
            ?: Notification.Builder(context, BADGE_CHANNEL)
                .setSmallIcon(R.drawable.ic_student_notice)
                .setContentTitle("EntrenaOP")
                .setContentText("Tienes avisos del preparador pendientes.")
                .setContentIntent(
                    PendingIntent.getActivity(
                        context, 7318,
                        Intent(Intent.ACTION_VIEW, Uri.parse("es.entrenaop://trainer-notices/"),
                            context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
                        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
                    ),
                )
                .setVisibility(Notification.VISIBILITY_PRIVATE)
                .setShowWhen(false)
                .setAutoCancel(true)
        try {
            manager.notify(
                STUDENT_TAG, active?.id ?: FCM_NOTIFICATION_ID,
                builder.setNumber(count).setOnlyAlertOnce(true).build(),
            )
        } catch (_: SecurityException) {
            // El usuario puede retirar el permiso entre la consulta y el envío.
        }
    }

    private companion object {
        const val STUDENT_TAG = "entrenaop_notices"
        // Firebase usa ID 0 con una etiqueta explícita. El aviso nuevo sustituye al resumen.
        const val FCM_NOTIFICATION_ID = 0
        const val BADGE_CHANNEL = "entrenaop_pending_notices"
    }
}
