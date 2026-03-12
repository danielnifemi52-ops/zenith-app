package com.example.zenith

import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor
import android.util.Log

class BlockOverlayActivity : FlutterActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        // Keep activity on top and non-modal if needed
        window.addFlags(WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED)
        window.addFlags(WindowManager.LayoutParams.FLAG_DISMISS_KEYGUARD)
        window.addFlags(WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON)
        
        val packageName = intent.getStringExtra("packageName") ?: ""
        val label = intent.getStringExtra("label") ?: ""
        
        Log.d("ZenithBlocking", "Overlay activity started for: $packageName ($label)")
    }

    override fun getInitialRoute(): String {
        val packageName = intent.getStringExtra("packageName") ?: ""
        val label = intent.getStringExtra("label") ?: ""
        return "/block-overlay?packageName=$packageName&label=$label"
    }

    override fun provideFlutterEngine(context: android.content.Context): FlutterEngine? {
        val cachedEngine = FlutterEngineCache.getInstance().get("zenith_engine")
        if (cachedEngine != null) return cachedEngine
        
        val engine = FlutterEngine(context)
        engine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint.createDefault()
        )
        FlutterEngineCache.getInstance().put("zenith_engine", engine)
        return engine
    }
}
