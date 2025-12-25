package com.adis.zupppshare

// import io.flutter.embedding.android.FlutterActivity

// class MainActivity : FlutterActivity()


// package com.example.file_explorer_flutter // <-- change to your package

import android.os.Build
import android.os.Bundle
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity: FlutterActivity() {
    private val CHANNEL = "storage_paths"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "getStoragePaths") {
                result.success(getStoragePaths())
            } else {
                result.notImplemented()
            }
        }
    }

    private fun getStoragePaths(): List<String> {
        val paths = mutableListOf<String>()

        // Primary & secondary external storage
        val dirs = getExternalFilesDirs(null)
        for (dir in dirs) {
            if (dir != null) {
                val path = dir.absolutePath
                val basePath = path.substringBefore("/Android/data")
                if (!paths.contains(basePath)) {
                    paths.add(basePath)
                }
            }
        }

        // Optionally, detect /storage mounts manually (requires MANAGE_EXTERNAL_STORAGE for Android 11+)
        val storageDir = File("/storage")
        if (storageDir.exists()) {
            storageDir.listFiles()?.forEach { file ->
                if (file.isDirectory && file.canRead() && !paths.contains(file.absolutePath)) {
                    paths.add(file.absolutePath)
                }
            }
        }

        return paths
    }
}
