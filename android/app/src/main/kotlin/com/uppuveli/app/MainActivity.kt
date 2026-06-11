package com.uppuveli.app

import android.os.Bundle
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Enable edge-to-edge display for Android 15+ compatibility
        // WindowCompat.enableEdgeToEdge() replaces the deprecated setDecorFitsSystemWindows approach
        // For Android 15+ (API 35+), edge-to-edge is automatically enabled, but calling this
        // explicitly ensures backward compatibility with earlier Android versions
        WindowCompat.enableEdgeToEdge(window)
        super.onCreate(savedInstanceState)
    }
}
