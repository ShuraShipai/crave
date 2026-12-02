package com.example.crave

import android.net.Uri
import android.content.Intent
import android.provider.Settings
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "crave/recipe_text",
        ).setMethodCallHandler { call, result ->
            if (call.method != "recognize") {
                result.notImplemented()
                return@setMethodCallHandler
            }

            val path = call.argument<String>("path")
            if (path.isNullOrBlank()) {
                result.error("INVALID_IMAGE_PATH", "The selected image is unavailable.", null)
                return@setMethodCallHandler
            }

            val recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
            try {
                val image = InputImage.fromFilePath(
                    applicationContext,
                    Uri.fromFile(File(path)),
                )
                recognizer.process(image)
                    .addOnSuccessListener { result.success(it.text) }
                    .addOnFailureListener {
                        result.error(
                            "RECIPE_TEXT_RECOGNITION_FAILED",
                            "Could not read text from this image.",
                            null,
                        )
                    }
                    .addOnCompleteListener { recognizer.close() }
            } catch (_: Exception) {
                recognizer.close()
                result.error(
                    "RECIPE_TEXT_RECOGNITION_FAILED",
                    "Could not read text from this image.",
                    null,
                )
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "crave/app_settings",
        ).setMethodCallHandler { call, result ->
            if (call.method != "openAppSettings") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            try {
                startActivity(
                    Intent(
                        Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.fromParts("package", packageName, null),
                    ),
                )
                result.success(true)
            } catch (_: Exception) {
                result.error("SETTINGS_UNAVAILABLE", "Could not open Settings.", null)
            }
        }
    }
}
