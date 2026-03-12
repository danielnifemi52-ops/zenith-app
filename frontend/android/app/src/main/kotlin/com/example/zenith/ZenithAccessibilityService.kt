package com.example.zenith

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import android.util.Log

class ZenithAccessibilityService : AccessibilityService() {

    companion object {
        var activeRules: List<Map<String, Any>> = emptyList()
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent) {
        if (event.eventType != AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED &&
            event.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) return

        val packageName = event.packageName?.toString() ?: return
        
        // Find rules for this package
        val rules = activeRules.filter { 
            it["target_identifier"] == packageName && it["target_type"] == "feature" && it["is_active"] == true
        }

        if (rules.isEmpty()) return

        val rootNode = rootInActiveWindow ?: return
        
        for (rule in rules) {
            val keyword = rule["target_identifier_feature"] as? String ?: continue
            if (findTextInNode(rootNode, keyword)) {
                Log.d("ZenithBlocking", "Feature Block Triggered: $keyword in $packageName")
                triggerBlock(packageName, rule["label"] as? String ?: "Blocked Feature")
                break
            }
        }
    }

    private fun findTextInNode(node: AccessibilityNodeInfo, text: String): Boolean {
        if (node.text?.toString()?.contains(text, ignoreCase = true) == true) return true
        if (node.contentDescription?.toString()?.contains(text, ignoreCase = true) == true) return true
        
        for (i in 0 until node.childCount) {
            val child = node.getChild(i) ?: continue
            if (findTextInNode(child, text)) return true
        }
        return false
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

    override fun onInterrupt() {}
}
