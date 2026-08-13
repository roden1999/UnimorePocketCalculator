package com.unimore.unimorepocketcalculator

import com.github.dart_lang.jni.JniPlugin
import com.github.dart_lang.jni_flutter.JniFlutterPlugin
import dev.fluttercommunity.plus.share.SharePlusPlugin
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugins.sharedpreferences.SharedPreferencesPlugin

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The checked-in registrations keep Android builds working on Windows
        // machines where Flutter cannot create plugin symlinks. The guards also
        // make this safe when GeneratedPluginRegistrant is available.
        if (!flutterEngine.plugins.has(JniPlugin::class.java)) {
            flutterEngine.plugins.add(JniPlugin())
        }
        if (!flutterEngine.plugins.has(JniFlutterPlugin::class.java)) {
            flutterEngine.plugins.add(JniFlutterPlugin())
        }
        if (!flutterEngine.plugins.has(SharePlusPlugin::class.java)) {
            flutterEngine.plugins.add(SharePlusPlugin())
        }
        if (!flutterEngine.plugins.has(SharedPreferencesPlugin::class.java)) {
            flutterEngine.plugins.add(SharedPreferencesPlugin())
        }
    }
}
