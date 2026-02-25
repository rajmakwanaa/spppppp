package com.studyspace.app.blocker

import android.content.Context
import android.provider.Settings
import org.json.JSONArray
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

object Prefs {
    private const val PREFS = "studyspace_blocker"
    private const val KEY_BLOCKED = "blocked_apps"
    private const val KEY_ENABLED = "blocker_enabled"

    private const val KEY_KEYWORDS = "blocked_keywords"
    private const val KEY_DOMAINS = "blocked_domains"
    private const val KEY_SHORTS_REELS = "shorts_reels_enabled"

    private const val KEY_BLOCK_COUNT_PREFIX = "block_count_" // +reason+_yyyyMMdd

    private const val KEY_NOTIF_BLOCK_ENABLED = "notif_block_enabled"
    private const val KEY_NOTIF_BLOCKED_COUNT_PREFIX = "notif_blocked_count_"

    // --- Domain timeline (best-effort via Accessibility) ---
    private const val KEY_DOMAIN_SESSIONS_PREFIX = "domain_sessions_" // + yyyyMMdd
    private const val KEY_CUR_DOMAIN = "cur_domain"
    private const val KEY_CUR_DOMAIN_START = "cur_domain_start"
    private const val KEY_CUR_DOMAIN_PKG = "cur_domain_pkg"
    private const val KEY_CUR_DOMAIN_LAST = "cur_domain_last"

    fun saveBlockedApps(ctx: Context, pkgs: List<String>) {
        val arr = JSONArray()
        pkgs.forEach { arr.put(it) }
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_BLOCKED, arr.toString())
            .apply()
    }

    fun saveBlockedKeywords(ctx: Context, keywords: List<String>) {
        val arr = JSONArray()
        keywords
            .map { it.trim() }
            .filter { it.isNotEmpty() }
            .forEach { arr.put(it) }
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_KEYWORDS, arr.toString())
            .apply()
    }

    fun getBlockedKeywords(ctx: Context): List<String> {
        val s = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_KEYWORDS, "[]") ?: "[]"
        return try {
            val arr = JSONArray(s)
            val out = mutableListOf<String>()
            for (i in 0 until arr.length()) {
                val v = arr.optString(i).trim()
                if (v.isNotEmpty()) out.add(v)
            }
            out
        } catch (e: Exception) {
            emptyList()
        }
    }

    fun saveBlockedDomains(ctx: Context, domains: List<String>) {
        val arr = JSONArray()
        domains
            .map { it.trim() }
            .filter { it.isNotEmpty() }
            .forEach { arr.put(it) }
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_DOMAINS, arr.toString())
            .apply()
    }

    fun getBlockedDomains(ctx: Context): List<String> {
        val s = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_DOMAINS, "[]") ?: "[]"
        return try {
            val arr = JSONArray(s)
            val out = mutableListOf<String>()
            for (i in 0 until arr.length()) {
                val v = arr.optString(i).trim()
                if (v.isNotEmpty()) out.add(v)
            }
            out
        } catch (e: Exception) {
            emptyList()
        }
    }

    fun isShortsReelsEnabled(ctx: Context): Boolean {
        return ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getBoolean(KEY_SHORTS_REELS, false)
    }

    fun setShortsReelsEnabled(ctx: Context, enabled: Boolean) {
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putBoolean(KEY_SHORTS_REELS, enabled)
            .apply()
    }

    fun getBlockedApps(ctx: Context): Set<String> {
        val s = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY_BLOCKED, "[]") ?: "[]"
        return try {
            val arr = JSONArray(s)
            val out = mutableSetOf<String>()
            for (i in 0 until arr.length()) {
                out.add(arr.optString(i))
            }
            out
        } catch (e: Exception) {
            emptySet()
        }
    }

    fun setEnabled(ctx: Context, enabled: Boolean) {
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putBoolean(KEY_ENABLED, enabled).apply()
    }

    fun isEnabled(ctx: Context): Boolean {
        return ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getBoolean(KEY_ENABLED, false)
    }

    fun isNotificationBlockingEnabled(ctx: Context): Boolean {
        return ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getBoolean(KEY_NOTIF_BLOCK_ENABLED, false)
    }

    fun setNotificationBlockingEnabled(ctx: Context, enabled: Boolean) {
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putBoolean(KEY_NOTIF_BLOCK_ENABLED, enabled)
            .apply()
    }

    private fun todayKey(prefix: String): String {
        val day = SimpleDateFormat("yyyyMMdd", Locale.US).format(Date())
        return prefix + day
    }

    private fun dayKeyFor(ms: Long): String {
        return SimpleDateFormat("yyyyMMdd", Locale.US).format(Date(ms))
    }

    private fun domainSessionsKeyFor(ms: Long): String {
        return KEY_DOMAIN_SESSIONS_PREFIX + dayKeyFor(ms)
    }

    private fun normalizeDomain(raw: String): String {
        var s = raw.trim().lowercase(Locale.US)
        if (s.startsWith("http://")) s = s.removePrefix("http://")
        if (s.startsWith("https://")) s = s.removePrefix("https://")
        if (s.startsWith("www.")) s = s.removePrefix("www.")
        // drop path/query
        val slash = s.indexOf('/')
        if (slash >= 0) s = s.substring(0, slash)
        val q = s.indexOf('?')
        if (q >= 0) s = s.substring(0, q)
        val hash = s.indexOf('#')
        if (hash >= 0) s = s.substring(0, hash)
        // drop port
        val colon = s.indexOf(':')
        if (colon >= 0) s = s.substring(0, colon)
        return s
    }

    /**
     * Called from Accessibility service when a browser URL/domain is detected.
     * Stores a best-effort per-day browsing timeline.
     */
    fun recordDomainSeen(ctx: Context, domainRaw: String, pkg: String, nowMs: Long) {
        val domain = normalizeDomain(domainRaw)
        if (domain.isEmpty()) return
        if (!domain.contains('.')) return
        if (domain.length > 90) return

        val prefs = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

        val curDomain = prefs.getString(KEY_CUR_DOMAIN, null)
        val curStart = prefs.getLong(KEY_CUR_DOMAIN_START, 0L)
        val curPkg = prefs.getString(KEY_CUR_DOMAIN_PKG, null)
        val curLast = prefs.getLong(KEY_CUR_DOMAIN_LAST, 0L)

        fun appendSegment(d: String, s: Long, e: Long) {
            if (e <= s) return
            if ((e - s) < 1000) return

            val key = domainSessionsKeyFor(s)
            val raw = prefs.getString(key, "[]") ?: "[]"
            val arr = try { JSONArray(raw) } catch (_: Exception) { JSONArray() }
            val obj = org.json.JSONObject()
            obj.put("d", d)
            obj.put("s", s)
            obj.put("e", e)
            arr.put(obj)

            // Keep list bounded to avoid very large prefs.
            val max = 1200
            val trimmed = if (arr.length() > max) {
                val out = JSONArray()
                val startIdx = (arr.length() - 900).coerceAtLeast(0)
                for (i in startIdx until arr.length()) {
                    out.put(arr.get(i))
                }
                out
            } else arr

            prefs.edit().putString(key, trimmed.toString()).apply()
        }

        // If domain changed (or browser pkg changed), close previous segment.
        if (curDomain != null && curStart > 0 && (curDomain != domain || curPkg != pkg)) {
            appendSegment(curDomain, curStart, nowMs)
        }

        // If we had a domain but it has been "stale" for too long, close it and restart.
        if (curDomain != null && curStart > 0 && curDomain == domain && (nowMs - curLast) > 45_000) {
            appendSegment(curDomain, curStart, nowMs)
        }

        // Update current
        prefs.edit()
            .putString(KEY_CUR_DOMAIN, domain)
            .putString(KEY_CUR_DOMAIN_PKG, pkg)
            .putLong(KEY_CUR_DOMAIN_START, if (curDomain == domain && curPkg == pkg && curStart > 0) curStart else nowMs)
            .putLong(KEY_CUR_DOMAIN_LAST, nowMs)
            .apply()
    }

    fun closeOpenDomainSession(ctx: Context, nowMs: Long) {
        val prefs = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val curDomain = prefs.getString(KEY_CUR_DOMAIN, null)
        val curStart = prefs.getLong(KEY_CUR_DOMAIN_START, 0L)
        if (curDomain != null && curStart > 0 && nowMs > curStart) {
            // Append a final segment.
            val key = domainSessionsKeyFor(curStart)
            val raw = prefs.getString(key, "[]") ?: "[]"
            val arr = try { JSONArray(raw) } catch (_: Exception) { JSONArray() }
            val obj = org.json.JSONObject()
            obj.put("d", curDomain)
            obj.put("s", curStart)
            obj.put("e", nowMs)
            arr.put(obj)
            prefs.edit().putString(key, arr.toString()).apply()
        }
        prefs.edit()
            .remove(KEY_CUR_DOMAIN)
            .remove(KEY_CUR_DOMAIN_START)
            .remove(KEY_CUR_DOMAIN_PKG)
            .remove(KEY_CUR_DOMAIN_LAST)
            .apply()
    }

    fun getDomainTimelineForDay(ctx: Context, dayStartMs: Long, dayEndMs: Long): List<Map<String, Any>> {
        val prefs = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val key = domainSessionsKeyFor(dayStartMs)
        val raw = prefs.getString(key, "[]") ?: "[]"
        val arr = try { JSONArray(raw) } catch (_: Exception) { JSONArray() }

        val out = ArrayList<Map<String, Any>>()

        for (i in 0 until arr.length()) {
            val o = arr.optJSONObject(i) ?: continue
            val d = o.optString("d", "")
            val s = o.optLong("s", 0L)
            val e = o.optLong("e", 0L)
            if (d.isEmpty() || s <= 0 || e <= 0) continue
            val ss = s.coerceAtLeast(dayStartMs)
            val ee = e.coerceAtMost(dayEndMs)
            if (ee > ss) {
                out.add(hashMapOf("domain" to d, "startMs" to ss, "endMs" to ee))
            }
        }

        // If an open session belongs to this day, include it as "still open" until dayEnd.
        val curDomain = prefs.getString(KEY_CUR_DOMAIN, null)
        val curStart = prefs.getLong(KEY_CUR_DOMAIN_START, 0L)
        val curLast = prefs.getLong(KEY_CUR_DOMAIN_LAST, 0L)
        if (curDomain != null && curStart >= dayStartMs && curStart < dayEndMs && curLast > 0) {
            val ee = dayEndMs
            if (ee > curStart) {
                out.add(hashMapOf("domain" to curDomain, "startMs" to curStart, "endMs" to ee))
            }
        }

        out.sortBy { (it["startMs"] as Long?) ?: 0L }
        return out
    }

    fun getDomainUsageForDay(ctx: Context, dayStartMs: Long, dayEndMs: Long): List<Map<String, Any>> {
        val timeline = getDomainTimelineForDay(ctx, dayStartMs, dayEndMs)
        val totals = HashMap<String, Long>()
        for (s in timeline) {
            val d = (s["domain"] as String?) ?: continue
            val st = (s["startMs"] as Long?) ?: 0L
            val en = (s["endMs"] as Long?) ?: 0L
            val dur = (en - st).coerceAtLeast(0L)
            if (dur <= 0) continue
            totals[d] = (totals[d] ?: 0L) + dur
        }

        return totals.entries
            .sortedByDescending { it.value }
            .take(80)
            .map { hashMapOf("domain" to it.key, "timeMs" to it.value) }
    }

    fun incrementNotificationBlocked(ctx: Context) {
        val prefs = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val k = todayKey(KEY_NOTIF_BLOCKED_COUNT_PREFIX)
        val cur = prefs.getInt(k, 0)
        prefs.edit().putInt(k, cur + 1).apply()
    }

    fun getNotificationBlockedToday(ctx: Context): Int {
        val prefs = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val k = todayKey(KEY_NOTIF_BLOCKED_COUNT_PREFIX)
        return prefs.getInt(k, 0)
    }

    fun incrementBlock(ctx: Context, reason: String) {
        val prefs = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val totalKey = todayKey(KEY_BLOCK_COUNT_PREFIX + "total_")
        val reasonKey = todayKey(KEY_BLOCK_COUNT_PREFIX + reason + "_")
        prefs.edit()
            .putInt(totalKey, prefs.getInt(totalKey, 0) + 1)
            .putInt(reasonKey, prefs.getInt(reasonKey, 0) + 1)
            .apply()
    }

    fun getBlockCountsToday(ctx: Context): Map<String, Int> {
        val prefs = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val out = HashMap<String, Int>()
        out["total"] = prefs.getInt(todayKey(KEY_BLOCK_COUNT_PREFIX + "total_"), 0)
        out["app"] = prefs.getInt(todayKey(KEY_BLOCK_COUNT_PREFIX + "app_"), 0)
        out["keyword"] = prefs.getInt(todayKey(KEY_BLOCK_COUNT_PREFIX + "keyword_"), 0)
        out["site"] = prefs.getInt(todayKey(KEY_BLOCK_COUNT_PREFIX + "site_"), 0)
        out["shorts"] = prefs.getInt(todayKey(KEY_BLOCK_COUNT_PREFIX + "shorts_"), 0)
        return out
    }

    fun isAccessibilityServiceEnabled(context: Context): Boolean {
        val service = context.packageName + "/.blocker.StudySpaceBlockerService"
        val enabledServices = Settings.Secure.getString(context.contentResolver, Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES)
            ?: return false
        return enabledServices.contains(service, ignoreCase = true)
    }
}
