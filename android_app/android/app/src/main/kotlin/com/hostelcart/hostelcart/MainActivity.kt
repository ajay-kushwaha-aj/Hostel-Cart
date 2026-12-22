package com.hostelcart.hostelcart

import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val PLATFORM_CHANNEL = "com.hostelcart.hostelcart/platform"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PLATFORM_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openUrl" -> {
                        val rawUrl = call.argument<String>("url")
                        if (rawUrl.isNullOrBlank()) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        try {
                            val uri = Uri.parse(rawUrl)
                            val intent = if (uri.scheme.equals("mailto", ignoreCase = true)) {
                                Intent(Intent.ACTION_SENDTO, uri)
                            } else {
                                Intent(Intent.ACTION_VIEW, uri)
                            }
                            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            if (intent.resolveActivity(packageManager) != null) {
                                startActivity(intent)
                                result.success(true)
                            } else {
                                result.success(false)
                            }
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                    "getInstalledApps" -> {
                        val packages = call.argument<List<String>>("packages") ?: emptyList()
                        val keywords = listOf(
                            "zepto",
                            "blinkit",
                            "grofers",
                            "swiggy",
                            "instamart",
                            "bigbasket",
                            "flipkart",
                            "amazon"
                        )
                        val found = linkedMapOf<String, Map<String, String>>()

                        // 1. Direct package lookup for exact known IDs.
                        for (pkg in packages) {
                            try {
                                val appInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                                    packageManager.getApplicationInfo(
                                        pkg,
                                        PackageManager.ApplicationInfoFlags.of(0)
                                    )
                                } else {
                                    @Suppress("DEPRECATION")
                                    packageManager.getApplicationInfo(pkg, 0)
                                }
                                val label = packageManager.getApplicationLabel(appInfo).toString()
                                found[pkg] = mapOf(
                                    "packageName" to pkg,
                                    "appName" to label
                                )
                            } catch (_: Exception) {
                                // Not found by exact package name.
                            }
                        }

                        // 2. Fallback scan of all launchable activities by package/label keyword.
                        try {
                            val launcherIntent = Intent(Intent.ACTION_MAIN)
                                .addCategory(Intent.CATEGORY_LAUNCHER)
                            val activities = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                                packageManager.queryIntentActivities(
                                    launcherIntent,
                                    PackageManager.ResolveInfoFlags.of(0)
                                )
                            } else {
                                @Suppress("DEPRECATION")
                                packageManager.queryIntentActivities(launcherIntent, 0)
                            }
                            for (info in activities) {
                                val pkg = info.activityInfo?.packageName ?: continue
                                if (found.containsKey(pkg)) continue
                                val label = info.loadLabel(packageManager).toString()
                                val haystack = "${pkg.lowercase()} ${label.lowercase()}"
                                if (keywords.any { haystack.contains(it) }) {
                                    found[pkg] = mapOf(
                                        "packageName" to pkg,
                                        "appName" to label
                                    )
                                }
                            }
                        } catch (_: Exception) {
                            // Ignore launcher scan error.
                        }

                        result.success(found.values.toList())
                    }
                    "openApp" -> {
                        val pkg = call.argument<String>("packageName")
                        if (pkg.isNullOrBlank()) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        try {
                            val launchIntent = packageManager.getLaunchIntentForPackage(pkg)
                            if (launchIntent != null) {
                                launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                startActivity(launchIntent)
                                result.success(true)
                            } else {
                                result.success(false)
                            }
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                    "getAppVersion" -> {
                        try {
                            val packageInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                                packageManager.getPackageInfo(
                                    packageName,
                                    PackageManager.PackageInfoFlags.of(0)
                                )
                            } else {
                                @Suppress("DEPRECATION")
                                packageManager.getPackageInfo(packageName, 0)
                            }
                            val versionCode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                                packageInfo.longVersionCode
                            } else {
                                @Suppress("DEPRECATION")
                                packageInfo.versionCode.toLong()
                            }
                            result.success(
                                mapOf(
                                    "versionName" to (packageInfo.versionName ?: "1.0.0"),
                                    "buildNumber" to versionCode.toString()
                                )
                            )
                        } catch (_: Exception) {
                            result.success(null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
