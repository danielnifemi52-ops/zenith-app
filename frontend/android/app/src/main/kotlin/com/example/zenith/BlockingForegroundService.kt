package com.example.zenith

import android.app.*
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import androidx.core.app.NotificationCompat
import java.util.*

class BlockingForegroundService : Service() {

    private val handler = Handler(Looper.getMainLooper())
    private var isRunning = false

    companion object {
        var activeRules: List<Map<String, Any>> = emptyList()
        private const val CHANNEL_ID = "ZenithBlockingService"
        private const val NOTIFICATION_ID = 888
    }

    private val checkTask = object : Runnable {
        override fun run() {
            if (!isRunning) return
            checkForegroundApp()
            handler.postDelayed(this, 500)
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        createNotificationChannel()
        val notification = NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Zenith is active")
            .setContentText("Monitoring for distractions...")
            .setSmallIcon(android.R.drawable.ic_lock_lock)
            .build()

        startForeground(NOTIFICATION_ID, notification)
        
        isRunning = true
        handler.post(checkTask)
        
        return START_STICKY
    }

    private fun checkForegroundApp() {
        val packageName = getForegroundPackage() ?: return
        
        val rule = activeRules.find { 
            it["target_identifier"] == packageName && it["target_type"] == "app" && it["is_active"] == true
        }

        if (rule != null && isWithinSchedule(rule)) {
            triggerBlock(packageName, rule["label"] as? String ?: "Blocked App")
        }
    }

    private fun getForegroundPackage(): String? {
        val usm = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val time = System.currentTimeMillis()
        val stats = usm.queryUsageStats(UsageStatsManager.INTERVAL_DAILY, time - 1000 * 60, time)
        
        return stats?.maxByOrNull { it.lastTimeUsed }?.packageName
    }

    private fun isWithinSchedule(rule: Map<String, Any>): Boolean {
        // Simple schedule check for example, can be expanded
        val scheduleStart = rule["schedule_start"] as? String ?: return true
        val scheduleEnd = rule["schedule_end"] as? String ?: return true
        
        val now = Calendar.getInstance()
        val currentHour = now.get(Calendar.HOUR_OF_DAY)
        val currentMin = now.get(Calendar.MINUTE)
        
        val startParts = scheduleStart.split(":")
        val endParts = scheduleEnd.split(":")
        
        if (startParts.size < 2 || endParts.size < 2) return true
        
        val startHour = startParts[0].toInt()
        val startMin = startParts[1].toInt()
        val endHour = endParts[0].toInt()
        val endMin = endParts[1].toInt()
        
        val currentTotal = currentHour * 60 + currentMin
        val startTotal = startHour * 60 + startMin
        val endTotal = endHour * 60 + endMin
        
        return currentTotal in startTotal..endTotal
    }

    private fun triggerBlock(packageName: String, label: String) {
        val intent = Intent(this, BlockOverlayActivity::class.java).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP)
            putExtra("packageName", packageName)
            putExtra("label", label)
        }
        startActivity(intent)
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val serviceChannel = NotificationChannel(
                CHANNEL_ID, "Zenith Blocking Service",
                NotificationManager.IMPORTANCE_DEFAULT
            )
            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(serviceChannel)
        }
    }

    override fun onDestroy() {
        isRunning = false
        handler.removeCallbacks(checkTask)
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
