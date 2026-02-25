package com.studyspace.app.services

import android.app.*
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.os.Build
import android.os.IBinder
import android.os.PowerManager
import android.view.*
import android.widget.TextView
import androidx.core.app.NotificationCompat
import com.studyspace.app.MainActivity
import com.studyspace.app.R

class FocusLockService : Service() {
    private var windowManager: WindowManager? = null
    private var overlayView: View? = null
    private var wakeLock: PowerManager.WakeLock? = null
    
    companion object {
        const val CHANNEL_ID = "focus_lock_channel"
        const val ACTION_START = "START_FOCUS_LOCK"
        const val ACTION_STOP = "STOP_FOCUS_LOCK"
        const val ACTION_UPDATE_TIME = "UPDATE_TIME"
        const val EXTRA_REMAINING_TIME = "remaining_time"
        private var isRunning = false
        
        fun isServiceRunning(): Boolean = isRunning
    }
    
    override fun onBind(intent: Intent?): IBinder? = null
    
    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
        acquireWakeLock()
        isRunning = true
    }
    
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_START -> {
                val remainingTime = intent.getStringExtra(EXTRA_REMAINING_TIME) ?: "25:00"
                startForeground(1, createNotification(remainingTime))
                showOverlay(remainingTime)
            }
            ACTION_UPDATE_TIME -> {
                val remainingTime = intent.getStringExtra(EXTRA_REMAINING_TIME) ?: "25:00"
                updateOverlay(remainingTime)
                updateNotification(remainingTime)
            }
            ACTION_STOP -> {
                stopFocusLock()
            }
        }
        return START_STICKY
    }
    
    private fun acquireWakeLock() {
        val powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
        wakeLock = powerManager.newWakeLock(
            PowerManager.SCREEN_BRIGHT_WAKE_LOCK or PowerManager.ACQUIRE_CAUSES_WAKEUP,
            "StudySpace::FocusLock"
        )
        wakeLock?.acquire(3 * 60 * 60 * 1000L) // 3 hours max
    }
    
    private fun showOverlay(time: String) {
        if (!android.provider.Settings.canDrawOverlays(this)) return
        
        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
        
        val layoutParams = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            else
                WindowManager.LayoutParams.TYPE_PHONE,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL or
                    WindowManager.LayoutParams.FLAG_WATCH_OUTSIDE_TOUCH or
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        )
        
        layoutParams.gravity = Gravity.CENTER
        
        // Create overlay view programmatically
        overlayView = createOverlayView(time)
        
        try {
            windowManager?.addView(overlayView, layoutParams)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
    
    private fun createOverlayView(time: String): View {
        val layout = android.widget.LinearLayout(this).apply {
            orientation = android.widget.LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(60, 60, 60, 60)
            setBackgroundColor(Color.parseColor("#E3F2FD"))
            elevation = 16f
        }
        
        val timerText = TextView(this).apply {
            id = R.id.timer_text
            text = time
            textSize = 48f
            setTextColor(Color.parseColor("#1976D2"))
            gravity = Gravity.CENTER
            typeface = android.graphics.Typeface.DEFAULT_BOLD
        }
        
        val titleText = TextView(this).apply {
            text = "Focus Session Active"
            textSize = 18f
            setTextColor(Color.parseColor("#424242"))
            gravity = Gravity.CENTER
            setPadding(0, 24, 0, 0)
        }
        
        val messageText = TextView(this).apply {
            text = "Stay focused! Return to Study Space to continue."
            textSize = 14f
            setTextColor(Color.parseColor("#757575"))
            gravity = Gravity.CENTER
            setPadding(0, 16, 0, 0)
        }
        
        val returnButton = android.widget.Button(this).apply {
            text = "Return to Study Space"
            textSize = 14f
            setBackgroundColor(Color.parseColor("#1976D2"))
            setTextColor(Color.WHITE)
            setPadding(40, 20, 40, 20)
            setOnClickListener {
                val intent = Intent(context, MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                }
                startActivity(intent)
            }
        }
        
        layout.addView(timerText)
        layout.addView(titleText)
        layout.addView(messageText)
        layout.addView(returnButton, android.widget.LinearLayout.LayoutParams(
            android.widget.LinearLayout.LayoutParams.WRAP_CONTENT,
            android.widget.LinearLayout.LayoutParams.WRAP_CONTENT
        ).apply {
            topMargin = 32
        })
        
        return layout
    }
    
    private fun updateOverlay(time: String) {
        overlayView?.findViewById<TextView>(R.id.timer_text)?.text = time
    }
    
    private fun createNotification(time: String): Notification {
        val intent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val pendingIntent = PendingIntent.getActivity(
            this, 0, intent,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M)
                PendingIntent.FLAG_IMMUTABLE
            else
                0
        )
        
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Focus Session Active")
            .setContentText("Time remaining: $time")
            .setSmallIcon(android.R.drawable.ic_lock_idle_lock)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .build()
    }
    
    private fun updateNotification(time: String) {
        val notification = createNotification(time)
        val manager = getSystemService(NotificationManager::class.java)
        manager?.notify(1, notification)
    }
    
    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Focus Lock",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Shows active focus session timer"
                setSound(null, null)
            }
            val manager = getSystemService(NotificationManager::class.java)
            manager?.createNotificationChannel(channel)
        }
    }
    
    private fun stopFocusLock() {
        try {
            overlayView?.let { windowManager?.removeView(it) }
        } catch (e: Exception) {
            e.printStackTrace()
        }
        wakeLock?.release()
        stopForeground(true)
        isRunning = false
        stopSelf()
    }
    
    override fun onDestroy() {
        stopFocusLock()
        super.onDestroy()
    }
}
