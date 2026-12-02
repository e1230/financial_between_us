package com.e1230.fbu.financial_between_us

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var linksChannel: MethodChannel? = null

    /** Link that launched the activity, until Dart asks for it once. */
    private var initialLink: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        // Native share sheet for plain text (see lib/core/platform/share_service.dart).
        MethodChannel(messenger, SHARE_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method != "shareText") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val text = call.argument<String>("text")
            if (text.isNullOrEmpty()) {
                result.error("invalid-argument", "Missing text", null)
                return@setMethodCallHandler
            }
            val send = Intent(Intent.ACTION_SEND).apply {
                type = "text/plain"
                putExtra(Intent.EXTRA_TEXT, text)
            }
            startActivity(Intent.createChooser(send, null))
            result.success(null)
        }

        // App settings screen, e.g. after the camera permission was denied,
        // and links in the browser, e.g. the download of an update
        // (see lib/core/platform/app_settings.dart).
        MethodChannel(messenger, SYSTEM_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "openAppSettings" -> {
                    val settings = Intent(
                        Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.fromParts("package", packageName, null),
                    ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    startActivity(settings)
                    result.success(null)
                }
                "openUrl" -> {
                    val url = call.argument<String>("url")
                    val uri = url?.let { Uri.parse(it) }
                    if (uri == null || (uri.scheme != "https" && uri.scheme != "http")) {
                        result.error("invalid-argument", "Invalid url", null)
                        return@setMethodCallHandler
                    }
                    val view = Intent(Intent.ACTION_VIEW, uri)
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    try {
                        startActivity(view)
                        result.success(null)
                    } catch (e: ActivityNotFoundException) {
                        result.error("no-activity", "No app can open the url", null)
                    }
                }
                else -> result.notImplemented()
            }
        }

        // Group invitation links (see lib/features/groups/data/invite_links.dart).
        initialLink = linkOf(intent)
        linksChannel = MethodChannel(messenger, LINKS_CHANNEL).apply {
            setMethodCallHandler { call, result ->
                if (call.method != "getInitialLink") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                result.success(initialLink)
                initialLink = null
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val link = linkOf(intent) ?: return
        linksChannel?.invokeMethod("onLink", link)
    }

    private fun linkOf(intent: Intent?): String? =
        if (intent?.action == Intent.ACTION_VIEW) intent.dataString else null

    private companion object {
        const val SHARE_CHANNEL = "fbu/share"
        const val SYSTEM_CHANNEL = "fbu/system"
        const val LINKS_CHANNEL = "fbu/links"
    }
}
