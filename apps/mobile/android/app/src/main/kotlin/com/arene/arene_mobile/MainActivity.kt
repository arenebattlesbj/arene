package com.arene.arene_mobile

import android.Manifest
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat

class MainActivity : FlutterActivity() {
    private var rtcPermissionResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, StudioSegmenter.CHANNEL).setMethodCallHandler(StudioSegmenter())
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.arene/live_permissions")
            .setMethodCallHandler { call, result ->
                if (call.method != "requestCameraAndMicrophone") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                if (rtcPermissionResult != null) {
                    result.error("request_in_progress", "Une demande de permission est déjà en cours.", null)
                    return@setMethodCallHandler
                }
                val permissions = arrayOf(Manifest.permission.CAMERA, Manifest.permission.RECORD_AUDIO)
                val missing = permissions.filter {
                    ContextCompat.checkSelfPermission(this, it) != PackageManager.PERMISSION_GRANTED
                }
                if (missing.isEmpty()) {
                    result.success(true)
                    return@setMethodCallHandler
                }
                rtcPermissionResult = result
                ActivityCompat.requestPermissions(this, missing.toTypedArray(), RTC_PERMISSION_REQUEST)
            }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != RTC_PERMISSION_REQUEST) return
        val result = rtcPermissionResult ?: return
        rtcPermissionResult = null
        result.success(grantResults.isNotEmpty() && grantResults.all { it == PackageManager.PERMISSION_GRANTED })
    }

    private companion object {
        const val RTC_PERMISSION_REQUEST = 8421
    }
}
