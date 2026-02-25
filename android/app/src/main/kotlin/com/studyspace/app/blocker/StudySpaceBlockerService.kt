package com.studyspace.app.blocker

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.graphics.PixelFormat
import android.os.Build
import android.view.LayoutInflater
import android.view.View
import android.view.WindowManager
import android.view.accessibility.AccessibilityEvent
import android.widget.TextView
import android.view.accessibility.AccessibilityNodeInfo
import com.studyspace.app.MainActivity
import com.studyspace.app.R
import java.util.Locale

class StudySpaceBlockerService : AccessibilityService() {

    private var overlay: View? = null
    private var wm: WindowManager? = null
    private var lastBlockedToken: String? = null
    private var lastBlockTime: Long = 0

    private var lastScanPkg: String? = null
    private var lastScanAt: Long = 0

    private var lastDomainPkg: String? = null
    private var lastDomainAt: Long = 0

    private var wasInBrowser: Boolean = false

    private val browserPkgs = setOf(
        "com.android.chrome",
        "org.mozilla.firefox",
        "com.microsoft.emmx",
        "com.opera.browser",
        "com.brave.browser",
        "com.sec.android.app.sbrowser"
    )

    private val shortApps = setOf(
        "com.google.android.youtube",
        "com.instagram.android",
        "com.zhiliaoapp.musically",
        "com.facebook.katana"
    )

    override fun onServiceConnected() {
        super.onServiceConnected()
        wm = getSystemService(WINDOW_SERVICE) as WindowManager
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        val pkg = event.packageName?.toString() ?: return

        val now = System.currentTimeMillis()

        // Domain tracking (best-effort) - works even if blocker toggle is OFF.
        // This powers "Browsing time by domain" in the Stats timeline.
        if (browserPkgs.contains(pkg)) {
            if (!(pkg == lastDomainPkg && (now - lastDomainAt) < 650)) {
                val rootForDomain = rootInActiveWindow
                if (rootForDomain != null) {
                    val dom = extractDomain(rootForDomain)
                    if (dom != null) {
                        Prefs.recordDomainSeen(this, dom, pkg, now)
                    }
                }
                lastDomainPkg = pkg
                lastDomainAt = now
            }
            wasInBrowser = true
        } else {
            if (wasInBrowser) {
                Prefs.closeOpenDomainSession(this, now)
            }
            wasInBrowser = false
        }

        // If blocking is disabled, we stop here (after domain tracking).
        if (!Prefs.isEnabled(this)) {
            removeOverlay()
            return
        }

        // Don't block our own app
        if (pkg == packageName) {
            removeOverlay()
            return
        }

        val blockedApps = Prefs.getBlockedApps(this)

        var reason: String? = null
        var msg = "This content is blocked right now. Go back to Study Space."

        // 1) App blocking
        if (blockedApps.contains(pkg)) {
            reason = "app"
            msg = "This app is blocked right now. Go back to Study Space."
        } else {
        // Throttle heavier scans
            if (pkg == lastScanPkg && (now - lastScanAt) < 350) {
                return
            }
            lastScanPkg = pkg
            lastScanAt = now

            val root = rootInActiveWindow
            if (root != null) {
                // 2) Shorts / Reels block (best-effort)
                if (Prefs.isShortsReelsEnabled(this)) {
                    if (isShortVideoContext(pkg, root)) {
                        reason = "shorts"
                        msg = "Shorts / Reels are blocked right now. Please go back."
                    }
                }

                // 3) Keyword block (best-effort)
                if (reason == null) {
                    val keywords = Prefs.getBlockedKeywords(this)
                    if (keywords.isNotEmpty() && containsKeywords(root, keywords)) {
                        reason = "keyword"
                        msg = "Blocked by keyword filter. Please go back."
                    }
                }

                // 4) Website/domain block (best-effort)
                if (reason == null && browserPkgs.contains(pkg)) {
                    val domains = Prefs.getBlockedDomains(this)
                    if (domains.isNotEmpty()) {
                        val dom = extractDomain(root)
                        if (dom != null && matchesAnyDomain(dom, domains)) {
                            reason = "site"
                            msg = "This website is blocked right now. Please go back."
                        } else if (containsDomains(root, domains)) {
                            // fallback (older browsers)
                            reason = "site"
                            msg = "This website is blocked right now. Please go back."
                        }
                    }
                }
            }
        }

        if (reason != null) {
            val now = System.currentTimeMillis()
            val token = "$pkg:$reason"
            if (token != lastBlockedToken || (now - lastBlockTime) > 1200) {
                lastBlockedToken = token
                lastBlockTime = now
                Prefs.incrementBlock(this, reason)
            }

            showOverlayIfPossible(msg)

            // Bring user back to Study Space
            val intent = Intent(this, MainActivity::class.java)
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            startActivity(intent)
        } else {
            removeOverlay()
        }
    }

    override fun onInterrupt() {
        removeOverlay()
    }

    private fun showOverlayIfPossible(message: String) {
        // TYPE_ACCESSIBILITY_OVERLAY is API 22+. If older, we skip overlay and just return to the app.
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.LOLLIPOP_MR1) return
        showOverlay(message)
    }

    private fun showOverlay(message: String) {
        if (overlay != null) return

        val inflater = LayoutInflater.from(this)
        val view = inflater.inflate(R.layout.block_overlay, null)

        view.findViewById<TextView?>(R.id.txtMessage)?.text = message

        view.findViewById<View>(R.id.btnBack).setOnClickListener {
            val intent = Intent(this, MainActivity::class.java)
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            startActivity(intent)
        }

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
            PixelFormat.TRANSLUCENT
        )

        wm?.addView(view, params)
        overlay = view
    }

    private fun removeOverlay() {
        val v = overlay ?: return
        try {
            wm?.removeView(v)
        } catch (_: Exception) { }
        overlay = null
        lastBlockedToken = null
    }

    private fun containsAnyText(root: AccessibilityNodeInfo, needles: List<String>): Boolean {
        val n = needles.map { it.lowercase(Locale.US) }
        var visited = 0

        fun dfs(node: AccessibilityNodeInfo?): Boolean {
            if (node == null) return false
            visited += 1
            if (visited > 140) return false

            val t = node.text?.toString()?.lowercase(Locale.US)
            val d = node.contentDescription?.toString()?.lowercase(Locale.US)
            if (t != null && n.any { t.contains(it) }) return true
            if (d != null && n.any { d.contains(it) }) return true

            for (i in 0 until node.childCount) {
                if (dfs(node.getChild(i))) return true
            }
            return false
        }

        return dfs(root)
    }

    private fun containsKeywords(root: AccessibilityNodeInfo, keywords: List<String>): Boolean {
        val k = keywords.map { it.lowercase(Locale.US) }
        return containsAnyText(root, k)
    }

    private fun containsDomains(root: AccessibilityNodeInfo, domains: List<String>): Boolean {
        val d = domains.map { it.lowercase(Locale.US) }
        return containsAnyText(root, d)
    }

    private fun matchesAnyDomain(domainRaw: String, blocked: List<String>): Boolean {
        val domain = domainRaw.trim().lowercase(Locale.US).removePrefix("www.")
        val list = blocked.map { it.trim().lowercase(Locale.US).removePrefix("www.") }.filter { it.isNotEmpty() }
        return list.any { b ->
            domain == b || domain.endsWith(".$b")
        }
    }

    private fun isShortVideoContext(pkg: String, root: AccessibilityNodeInfo): Boolean {
        // TikTok is basically shorts-only.
        if (pkg == "com.zhiliaoapp.musically") return true

        // YouTube: prefer selected "Shorts" tab or reel/shorts resource ids.
        if (pkg == "com.google.android.youtube") {
            if (hasSelectedLabel(root, "shorts")) return true
            if (hasViewIdContains(root, listOf("shorts", "reel"))) return true
            if (hasAnyText(root, listOf("shorts"), strict = false)) return true
        }

        // Instagram
        if (pkg == "com.instagram.android") {
            if (hasSelectedLabel(root, "reels")) return true
            if (hasViewIdContains(root, listOf("reels"))) return true
            if (hasAnyText(root, listOf("reels"), strict = false)) return true
        }

        // Facebook
        if (pkg == "com.facebook.katana") {
            if (hasSelectedLabel(root, "reels")) return true
            if (hasAnyText(root, listOf("reels"), strict = false)) return true
        }

        // Generic fallback
        return containsAnyText(root, listOf("shorts", "reels"))
    }

    private fun hasSelectedLabel(root: AccessibilityNodeInfo, label: String): Boolean {
        val needle = label.lowercase(Locale.US)
        var visited = 0
        fun dfs(node: AccessibilityNodeInfo?): Boolean {
            if (node == null) return false
            visited += 1
            if (visited > 220) return false
            val t = node.text?.toString()?.lowercase(Locale.US)
            if (t == needle && node.isSelected) return true
            for (i in 0 until node.childCount) {
                if (dfs(node.getChild(i))) return true
            }
            return false
        }
        return dfs(root)
    }

    private fun hasViewIdContains(root: AccessibilityNodeInfo, parts: List<String>): Boolean {
        val p = parts.map { it.lowercase(Locale.US) }
        var visited = 0
        fun dfs(node: AccessibilityNodeInfo?): Boolean {
            if (node == null) return false
            visited += 1
            if (visited > 260) return false
            val id = node.viewIdResourceName?.lowercase(Locale.US)
            if (id != null && p.any { id.contains(it) }) return true
            for (i in 0 until node.childCount) {
                if (dfs(node.getChild(i))) return true
            }
            return false
        }
        return dfs(root)
    }

    private fun hasAnyText(root: AccessibilityNodeInfo, needles: List<String>, strict: Boolean): Boolean {
        val n = needles.map { it.lowercase(Locale.US) }
        var visited = 0
        fun dfs(node: AccessibilityNodeInfo?): Boolean {
            if (node == null) return false
            visited += 1
            if (visited > 220) return false
            val t = node.text?.toString()?.lowercase(Locale.US)
            val d = node.contentDescription?.toString()?.lowercase(Locale.US)
            if (t != null) {
                if (strict) {
                    if (n.any { t == it }) return true
                } else {
                    if (n.any { t.contains(it) }) return true
                }
            }
            if (d != null) {
                if (strict) {
                    if (n.any { d == it }) return true
                } else {
                    if (n.any { d.contains(it) }) return true
                }
            }
            for (i in 0 until node.childCount) {
                if (dfs(node.getChild(i))) return true
            }
            return false
        }
        return dfs(root)
    }

    private fun extractDomain(root: AccessibilityNodeInfo): String? {
        // Best-effort: try to read address bar / omnibox text.
        var visited = 0

        fun cleanCandidate(raw: String): String? {
            var s = raw.trim().lowercase(Locale.US)
            if (s.length < 4 || s.length > 120) return null
            // Avoid multi-word text.
            if (s.contains(' ')) return null

            // Remove scheme & leading stuff.
            if (s.startsWith("http://")) s = s.removePrefix("http://")
            if (s.startsWith("https://")) s = s.removePrefix("https://")
            if (s.startsWith("www.")) s = s.removePrefix("www.")
            // keep only host
            val slash = s.indexOf('/')
            if (slash >= 0) s = s.substring(0, slash)
            val q = s.indexOf('?')
            if (q >= 0) s = s.substring(0, q)
            val hash = s.indexOf('#')
            if (hash >= 0) s = s.substring(0, hash)
            val colon = s.indexOf(':')
            if (colon >= 0) s = s.substring(0, colon)

            if (!s.contains('.')) return null
            if (s.any { it == '\n' || it == '\t' }) return null
            // Very rough host validation.
            if (!s.matches(Regex("[a-z0-9.-]+"))) return null
            return s
        }

        fun dfs(node: AccessibilityNodeInfo?): String? {
            if (node == null) return null
            visited += 1
            if (visited > 420) return null

            val viewId = node.viewIdResourceName?.lowercase(Locale.US)
            val cls = node.className?.toString()?.lowercase(Locale.US)
            val text = node.text?.toString()
            val desc = node.contentDescription?.toString()

            // Prefer nodes that look like an address bar.
            val looksLikeAddress = (viewId != null && (
                viewId.contains("url") ||
                viewId.contains("omnibox") ||
                viewId.contains("address") ||
                viewId.contains("location")
            )) || (cls != null && (cls.contains("edittext") || cls.contains("textfield")))

            if (looksLikeAddress) {
                val cand = cleanCandidate(text ?: desc ?: "")
                if (cand != null) return cand
            }

            // Fallback: scan any node text/desc for a domain-like string.
            val cand2 = cleanCandidate(text ?: "") ?: cleanCandidate(desc ?: "")
            if (cand2 != null) return cand2

            for (i in 0 until node.childCount) {
                val got = dfs(node.getChild(i))
                if (got != null) return got
            }
            return null
        }

        return dfs(root)
    }
}
