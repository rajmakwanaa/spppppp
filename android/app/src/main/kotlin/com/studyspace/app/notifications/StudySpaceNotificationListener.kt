package com.studyspace.app.notifications

import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import com.studyspace.app.blocker.Prefs

class StudySpaceNotificationListener : NotificationListenerService() {

    override fun onNotificationPosted(sbn: StatusBarNotification) {
        try {
            val ctx = applicationContext
            if (!Prefs.isEnabled(ctx)) return
            if (!Prefs.isNotificationBlockingEnabled(ctx)) return

            val blocked = Prefs.getBlockedApps(ctx)
            if (blocked.contains(sbn.packageName)) {
                cancelNotification(sbn.key)
                Prefs.incrementNotificationBlocked(ctx)
            }
        } catch (_: Exception) {
            // ignore
        }
    }
}
