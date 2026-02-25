package com.studyspace.app.usage

import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.os.Build
import java.util.Calendar
import com.studyspace.app.blocker.Prefs

object UsageStatsHelper {

    private val BROWSER_PACKAGES = setOf(
        "com.android.chrome",
        "com.chrome.beta",
        "com.chrome.dev",
        "com.chrome.canary",
        "org.mozilla.firefox",
        "org.mozilla.firefox_beta",
        "com.microsoft.emmx", // Edge
        "com.opera.browser",
        "com.opera.mini.native",
        "com.brave.browser",
        "com.sec.android.app.sbrowser" // Samsung Internet
    )

    private fun todayRange(nowMs: Long): Pair<Long, Long> {
        val cal = Calendar.getInstance()
        cal.timeInMillis = nowMs
        cal.set(Calendar.HOUR_OF_DAY, 0)
        cal.set(Calendar.MINUTE, 0)
        cal.set(Calendar.SECOND, 0)
        cal.set(Calendar.MILLISECOND, 0)
        return Pair(cal.timeInMillis, nowMs)
    }

    private fun dayStartLocal(ms: Long): Long {
        val cal = Calendar.getInstance()
        cal.timeInMillis = ms
        cal.set(Calendar.HOUR_OF_DAY, 0)
        cal.set(Calendar.MINUTE, 0)
        cal.set(Calendar.SECOND, 0)
        cal.set(Calendar.MILLISECOND, 0)
        return cal.timeInMillis
    }

    fun getUsageForDay(ctx: Context, dayStartMs: Long): Map<String, Any> {
        val start = dayStartLocal(dayStartMs)
        val endFull = start + 24L * 60L * 60L * 1000L
        val now = System.currentTimeMillis()
        val end = if (now < endFull) now else endFull
        return getUsageForRange(ctx, start, end)
    }

    fun hasUsageAccess(ctx: Context): Boolean {
        try {
            val appOps = ctx.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
            val uid = android.os.Process.myUid()
            val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                appOps.unsafeCheckOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, uid, ctx.packageName)
            } else {
                appOps.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, uid, ctx.packageName)
            }
            if (mode == AppOpsManager.MODE_ALLOWED) return true
        } catch (_: Exception) {
            // fall back
        }

        return try {
            val usm = ctx.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
            val now = System.currentTimeMillis()
            val stats = usm.queryUsageStats(
                UsageStatsManager.INTERVAL_DAILY,
                now - 60_000,
                now
            )
            stats != null && stats.isNotEmpty()
        } catch (_: Exception) {
            false
        }
    }

    /**
     * Returns a map encodable by Flutter MethodChannel.
     *
     * {
     *  dayStartMs, dayEndMs, screenTimeMs, browsingTimeMs, unlockCount,
     *  apps: [{package, timeMs, launches}],
     *  timeline: [{package, startMs, endMs}]
     * }
     */
    fun getTodayUsage(ctx: Context): Map<String, Any> {
        val now = System.currentTimeMillis()
        val (startMs, endMs) = todayRange(now)
        return getUsageForRange(ctx, startMs, endMs)
    }

    private fun getUsageForRange(ctx: Context, startMs: Long, endMs: Long): Map<String, Any> {

        val durations = HashMap<String, Long>()
        val launches = HashMap<String, Int>()
        val timeline = ArrayList<Map<String, Any>>()

        var unlockCount = 0

        fun addSegment(pkg: String, s: Long, e: Long) {
            val d = e - s
            if (d <= 1500) return
            durations[pkg] = (durations[pkg] ?: 0L) + d
            timeline.add(
                hashMapOf(
                    "package" to pkg,
                    "startMs" to s,
                    "endMs" to e
                )
            )
        }

        try {
            val usm = ctx.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
            val events = usm.queryEvents(startMs, endMs)
            val e = UsageEvents.Event()

            var currentPkg: String? = null
            var currentStart = 0L

            while (events.hasNextEvent()) {
                events.getNextEvent(e)
                val pkg = e.packageName ?: continue

                when (e.eventType) {
                    UsageEvents.Event.ACTIVITY_RESUMED -> {
                        launches[pkg] = (launches[pkg] ?: 0) + 1

                        // Close previous segment (switching apps)
                        if (currentPkg != null && currentStart > 0 && e.timeStamp > currentStart) {
                            addSegment(currentPkg!!, currentStart, e.timeStamp)
                        }
                        currentPkg = pkg
                        currentStart = e.timeStamp
                    }

                    UsageEvents.Event.ACTIVITY_PAUSED,
                    UsageEvents.Event.ACTIVITY_STOPPED -> {
                        if (currentPkg == pkg && currentStart > 0 && e.timeStamp > currentStart) {
                            addSegment(pkg, currentStart, e.timeStamp)
                            currentPkg = null
                            currentStart = 0L
                        }
                    }

                    UsageEvents.Event.KEYGUARD_HIDDEN -> {
                        unlockCount += 1
                    }

                    else -> {
                        // ignore
                    }
                }
            }

            // Close last segment if still open
            if (currentPkg != null && currentStart > 0 && endMs > currentStart) {
                addSegment(currentPkg!!, currentStart, endMs)
            }
        } catch (_: Exception) {
            // ignore and return best-effort
        }

        val excluded = setOf(
            ctx.packageName,
            "android",
            "com.android.systemui"
        )

        var screenTimeMs = 0L
        var browsingTimeMs = 0L
        for ((pkg, d) in durations) {
            if (!excluded.contains(pkg)) screenTimeMs += d
            if (BROWSER_PACKAGES.contains(pkg)) browsingTimeMs += d
        }

        val appEntries = durations.entries
            .map { it.key to it.value }
            .sortedByDescending { it.second }
            .take(60)

        val apps = ArrayList<Map<String, Any>>()
        for ((pkg, d) in appEntries) {
            apps.add(
                hashMapOf(
                    "package" to pkg,
                    "timeMs" to d,
                    "launches" to (launches[pkg] ?: 0)
                )
            )
        }

        // Total launches (only for packages we saw)
        val totalLaunches = launches.values.fold(0) { acc, v -> acc + v }

        val domainTimeline = Prefs.getDomainTimelineForDay(ctx, startMs, endMs)
        val domainUsage = Prefs.getDomainUsageForDay(ctx, startMs, endMs)

        return hashMapOf(
            "dayStartMs" to startMs,
            "dayEndMs" to endMs,
            "screenTimeMs" to screenTimeMs,
            "browsingTimeMs" to browsingTimeMs,
            "unlockCount" to unlockCount,
            "totalLaunches" to totalLaunches,
            "apps" to apps,
            "timeline" to timeline,
            "domains" to domainUsage,
            "domainTimeline" to domainTimeline
        )
    }
}
