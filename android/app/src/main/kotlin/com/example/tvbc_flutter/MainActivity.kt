package com.example.tvbc_flutter

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pendingQuery: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val query = intent?.getStringExtra("query") ?: intent?.dataString
        if (query != null) pendingQuery = query
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.example.tvbc_flutter/search_intent")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getInitialQuery" -> result.success(pendingQuery)
                    else -> result.notImplemented()
                }
            }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val query = intent.getStringExtra("query")
        if (query != null) {
            MethodChannel(
                (flutterEngine?.dartExecutor?.binaryMessenger ?: return),
                "com.example.tvbc_flutter/search_intent"
            ).invokeMethod("initialQuery", query)
        }
    }
}
