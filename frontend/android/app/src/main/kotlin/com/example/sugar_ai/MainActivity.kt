package com.example.sugar_ai

import android.content.Intent
import com.google.android.gms.auth.api.identity.AuthorizationRequest
import com.google.android.gms.auth.api.identity.Identity
import com.google.android.gms.common.api.Scope
import com.google.android.gms.common.api.ApiException
import ai.onnxruntime.OnnxTensor
import ai.onnxruntime.OrtEnvironment
import ai.onnxruntime.OrtSession
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.nio.FloatBuffer
import java.util.Locale
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private var farmChat: FarmChat? = null
    private var pending: MethodChannel.Result? = null
    private val auth by lazy { Identity.getAuthorizationClient(this) }
    private val settings by lazy { getSharedPreferences("earth", MODE_PRIVATE) }

    private fun finishAuth(token: String?) {
        val reply = pending ?: return
        pending = null
        if (token.isNullOrBlank()) reply.error("auth", "Google authorization failed", null)
        else reply.success(token)
    }

    private fun failAuth(error: Exception? = null, code: String = "auth") {
        val reply = pending ?: return
        pending = null
        // Report only the public status code, never the result Intent or token.
        reply.error(code, "Google authorization incomplete", (error as? ApiException)?.statusCode)
    }

    private fun authorize(reply: MethodChannel.Result, chooseAccount: Boolean) {
        if (pending != null) {
            reply.error("busy", "Authorization in progress", null)
            return
        }
        pending = reply
        val builder = AuthorizationRequest.builder().setRequestedScopes(
            listOf(Scope("https://www.googleapis.com/auth/earthengine.readonly"))
        )
        if (chooseAccount) builder.setPrompt(AuthorizationRequest.Prompt.SELECT_ACCOUNT)
        auth.authorize(builder.build()).addOnSuccessListener { response ->
            if (response.hasResolution()) {
                try {
                    startIntentSenderForResult(response.pendingIntent!!.intentSender, 8143, null, 0, 0, 0)
                } catch (error: Exception) { failAuth(error, "launch") }
            } else finishAuth(response.accessToken)
        }.addOnFailureListener { failAuth(it) }.addOnCanceledListener { failAuth(code = "cancel") }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != 8143) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        // Google may return an ApiException in the Intent even with RESULT_CANCELED.
        if (data == null) {
            failAuth(code = if (resultCode == RESULT_CANCELED) "cancel" else "empty")
            return
        }
        try {
            finishAuth(auth.getAuthorizationResultFromIntent(data).accessToken)
        } catch (error: Exception) {
            failAuth(error)
        }
    }

    private val worker = Executors.newSingleThreadExecutor()
    private val environment by lazy { OrtEnvironment.getEnvironment() }
    private val labels by lazy { assets.open("leaf-labels.txt").bufferedReader().use { it.readLines() } }
    private val model = lazy {
        OrtSession.SessionOptions().use { options ->
            options.setIntraOpNumThreads(2)
            val bytes = assets.open("leaf.onnx").use { it.readBytes() }
            environment.createSession(bytes, options)
        }
    }

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        farmChat = FarmChat(applicationContext, engine.dartExecutor.binaryMessenger)
        MethodChannel(engine.dartExecutor.binaryMessenger, "in.caneiq.android/earth")
            .setMethodCallHandler { call, reply ->
                when (call.method) {
                    "authorize" -> authorize(reply, call.arguments == true)
                    "project" -> reply.success(settings.getString("project", null))
                    "save" -> {
                        settings.edit().putString("project", call.arguments as? String).apply()
                        reply.success(null)
                    }
                    else -> reply.notImplemented()
                }
            }
        MethodChannel(engine.dartExecutor.binaryMessenger, "in.caneiq.android/leaf")
            .setMethodCallHandler { call, result ->
                val path = call.arguments as? String
                if (call.method != "scan" || path == null) {
                    result.notImplemented()
                } else {
                    worker.execute {
                        try {
                            val response = scan(path)
                            runOnUiThread { result.success(response) }
                        } catch (e: Exception) {
                            android.util.Log.e("CaneIQ", "On-device scan failed", e)
                            runOnUiThread { result.error("scan", "Could not scan this photo. Please retry.", null) }
                        }
                    }
                }
            }
    }

    override fun onDestroy() {
        farmChat?.close()
        worker.execute { if (model.isInitialized()) model.value.close() }
        worker.shutdown()
        super.onDestroy()
    }

    // Same brightness, green-channel and Laplacian variance gates as ai_diagnosis.py.
    private fun acceptable(image: Bitmap): Boolean {
        val w = image.width
        val h = image.height
        if (w < 3 || h < 3) return false
        val gray = IntArray(w * h)
        image.getPixels(gray, 0, w, 0, 0, w, h)
        var red = 0L
        var green = 0L
        var brightness = 0L
        for (i in gray.indices) {
            val p = gray[i]
            val r = (p shr 16) and 255
            val g = (p shr 8) and 255
            red += r
            green += g
            gray[i] = (299 * r + 587 * g + 114 * (p and 255) + 500) / 1000
            brightness += gray[i]
        }
        if (green >= red * 0.9) return true
        if (brightness.toDouble() / gray.size !in 50.0..200.0) return false
        var sum = 0.0
        var squares = 0.0
        for (y in 1 until h - 1) for (x in 1 until w - 1) {
            val i = y * w + x
            val v = gray[i-w] + gray[i+w] + gray[i-1] + gray[i+1] - 4 * gray[i]
            sum += v
            squares += v * v
        }
        val n = (w - 2) * (h - 2)
        return squares / n - (sum / n) * (sum / n) > 80
    }

    private fun scan(path: String): Map<String, String> {
        val opts = BitmapFactory.Options().apply { inJustDecodeBounds = true; inSampleSize = 1 }
        BitmapFactory.decodeFile(path, opts)
        while (maxOf(opts.outWidth, opts.outHeight) / opts.inSampleSize > 2048) opts.inSampleSize *= 2
        opts.inJustDecodeBounds = false
        val source = requireNotNull(BitmapFactory.decodeFile(path, opts))
        if (!acceptable(source)) {
            source.recycle()
            return mapOf("status" to "Rejected", "message" to "Leaf not detected.")
        }
        val bitmap = Bitmap.createScaledBitmap(source, 224, 224, true)
        val area = 224 * 224
        val pixels = IntArray(area)
        bitmap.getPixels(pixels, 0, 224, 0, 0, 224, 224)
        if (bitmap !== source) bitmap.recycle()
        source.recycle()
        val data = FloatArray(area * 3)
        for (i in pixels.indices) {
            val p = pixels[i]
            data[i] = (((p shr 16) and 255) / 255f - 0.485f) / 0.229f
            data[i+area] = (((p shr 8) and 255) / 255f - 0.456f) / 0.224f
            data[i+2*area] = ((p and 255) / 255f - 0.406f) / 0.225f
        }
        val scores = OnnxTensor.createTensor(environment, FloatBuffer.wrap(data), longArrayOf(1,3,224,224)).use { tensor ->
            model.value.run(mapOf("image" to tensor)).use { output ->
                (output[0].value as Array<*>)[0] as FloatArray
            }
        }
        val index = scores.indices.maxBy { scores[it] }
        if (scores[index] < 0.65f) return mapOf("status" to "Warning", "message" to "Low confidence prediction.")
        return mapOf("status" to "Success", "disease" to labels[index],
            "confidence" to String.format(Locale.US, "%.2f%%", scores[index]*100))
    }
}
