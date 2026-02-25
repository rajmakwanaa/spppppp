package com.studyspace.app

import android.content.Intent
import android.net.Uri
import android.provider.Settings
import androidx.annotation.NonNull
import android.content.ComponentName
import android.os.Build
import com.studyspace.app.blocker.Prefs
import com.studyspace.app.usage.UsageStatsHelper
import com.studyspace.app.notifications.StudySpaceNotificationListener
import com.studyspace.app.services.FocusLockService
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "studyspace/blocker"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "setBlockedApps" -> {
                    val args = call.arguments as Map<*, *>
                    val pkgs = args["packages"] as List<*>
                    Prefs.saveBlockedApps(this, pkgs.filterIsInstance<String>())
                    result.success(null)
                }
                "getBlockedKeywords" -> {
                    result.success(Prefs.getBlockedKeywords(this))
                }
                "setBlockedKeywords" -> {
                    val args = call.arguments as Map<*, *>
                    val list = (args["keywords"] as? List<*>) ?: emptyList<Any>()
                    Prefs.saveBlockedKeywords(this, list.filterIsInstance<String>())
                    result.success(null)
                }
                "getBlockedDomains" -> {
                    result.success(Prefs.getBlockedDomains(this))
                }
                "setBlockedDomains" -> {
                    val args = call.arguments as Map<*, *>
                    val list = (args["domains"] as? List<*>) ?: emptyList<Any>()
                    Prefs.saveBlockedDomains(this, list.filterIsInstance<String>())
                    result.success(null)
                }
                "getShortsReelsEnabled" -> {
                    result.success(Prefs.isShortsReelsEnabled(this))
                }
                "setShortsReelsEnabled" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    Prefs.setShortsReelsEnabled(this, enabled)
                    result.success(null)
                }
                "setBlockerEnabled" -> {
                    val args = call.arguments as Map<*, *>
                    val enabled = args["enabled"] as Boolean
                    Prefs.setEnabled(this, enabled)
                    result.success(null)
                }
                "isAccessibilityEnabled" -> {
                    result.success(Prefs.isAccessibilityServiceEnabled(this))
                }
                "openAccessibilitySettings" -> {
                    startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                    result.success(null)
                }
                "hasUsageAccess" -> {
                    result.success(UsageStatsHelper.hasUsageAccess(this))
                }
                "openUsageAccessSettings" -> {
                    startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                    result.success(null)
                }
                "getTodayUsage" -> {
                    result.success(UsageStatsHelper.getTodayUsage(this))
                }
                "getUsageForDay" -> {
                    val n = call.argument<Number>("dayStartMs") ?: 0
                    result.success(UsageStatsHelper.getUsageForDay(this, n.toLong()))
                }
                "hasNotificationAccess" -> {
                    val enabled = Settings.Secure.getString(
                        contentResolver,
                        "enabled_notification_listeners"
                    ) ?: ""
                    val cn = ComponentName(this, StudySpaceNotificationListener::class.java)
                    result.success(enabled.contains(cn.flattenToString()))
                }
                "openNotificationAccessSettings" -> {
                    startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                    result.success(null)
                }
                "getNotificationBlockingEnabled" -> {
                    result.success(Prefs.isNotificationBlockingEnabled(this))
                }
                "setNotificationBlockingEnabled" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    Prefs.setNotificationBlockingEnabled(this, enabled)
                    result.success(null)
                }
                "getNotificationsBlockedToday" -> {
                    result.success(Prefs.getNotificationBlockedToday(this))
                }
                "getBlockCountsToday" -> {
                    result.success(Prefs.getBlockCountsToday(this))
                }
                "startFocusLock" -> {
                    val time = call.argument<String>("time") ?: "25:00"
                    val intent = Intent(this, FocusLockService::class.java).apply {
                        action = FocusLockService.ACTION_START
                        putExtra(FocusLockService.EXTRA_REMAINING_TIME, time)
                    }
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        startForegroundService(intent)
                    } else {
                        startService(intent)
                    }
                    result.success(null)
                }
                "updateFocusLockTime" -> {
                    val time = call.argument<String>("time") ?: "25:00"
                    val intent = Intent(this, FocusLockService::class.java).apply {
                        action = FocusLockService.ACTION_UPDATE_TIME
                        putExtra(FocusLockService.EXTRA_REMAINING_TIME, time)
                    }
                    startService(intent)
                    result.success(null)
                }
                "stopFocusLock" -> {
                    val intent = Intent(this, FocusLockService::class.java).apply {
                        action = FocusLockService.ACTION_STOP
                    }
                    startService(intent)
                    result.success(null)
                }
                "isFocusLockRunning" -> {
                    result.success(FocusLockService.isServiceRunning())
                }
                "canDrawOverlays" -> {
                    result.success(Settings.canDrawOverlays(this))
                }
                "openOverlaySettings" -> {
                    val intent = Intent(
                        Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                        Uri.parse("package:$packageName")
                    )
                    startActivity(intent)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }
}
