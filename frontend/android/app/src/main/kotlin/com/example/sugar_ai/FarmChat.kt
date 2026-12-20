package com.example.sugar_ai

import android.content.Context
import android.os.Process
import com.google.ai.edge.litertlm.*
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.*
import java.io.File
import java.io.FileOutputStream
import java.net.HttpURLConnection
import java.net.URL
import java.security.MessageDigest

/** A single operation owns the model. No field data leaves this channel. */
class FarmChat(context: Context, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "in.caneiq.android/chat")
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private var task: Job? = null
    private val model = File(context.noBackupFilesDir, "qwen3-0.6b-v1.litertlm")
    private val partial = File(model.path + ".part")
    private val cache = File(context.cacheDir, "farm-chat")

    companion object {
        const val SIZE = 343490560L
        const val SHA = "bf1aba9ce8d963124407353c6aa4cbf72eba78db21ae133de983eac672ce83e0"
        const val SOURCE = "https://huggingface.co/litert-community/Qwen3-0.6B/resolve/8d42ab5f1db14cad987fac57aeb17d070f9e180d/Qwen3-0.6B_dynamic_wi4b32_afp32.litertlm"
    }

    init {
        channel.setMethodCallHandler { call, reply ->
            when (call.method) {
                "status" -> reply.success(when {
                    !Process.is64Bit() -> "unsupported"
                    model.length() == SIZE -> "ready"
                    partial.length() > 0 -> "partial"
                    else -> "missing"
                })
                "stop" -> {
                    task?.cancel()
                    reply.success(null)
                }
                "download", "ask", "remove" -> {
                    if (task?.isActive == true) {
                        reply.error("busy", null, null)
                        return@setMethodCallHandler
                    }
                    val previous = task
                    task = scope.launch {
                        try {
                            previous?.join()
                            withContext(Dispatchers.IO) {
                                when (call.method) {
                                    "download" -> install()
                                    "ask" -> generate(call.argument<String>("system")!!, call.argument<String>("question")!!)
                                    else -> {
                                        for (file in listOf(model, partial)) check(!file.exists() || file.delete())
                                        cache.deleteRecursively()
                                    }
                                }
                            }
                            reply.success(null)
                        } catch (_: CancellationException) {
                            reply.error("cancelled", null, null)
                        } catch (_: LinkageError) {
                            reply.error("unsupported", null, null)
                        } catch (e: Exception) {
                            reply.error(if (e is LowStorage) "storage" else call.method, null, null)
                        }
                    }
                }
                else -> reply.notImplemented()
            }
        }
    }

    private class LowStorage : Exception()

    private suspend fun install() {
        if (partial.length() > SIZE) check(partial.delete())
        val start = partial.length()
        if (partial.parentFile!!.usableSpace < SIZE - start + 420_000_000L) throw LowStorage()
        if (start < SIZE) {
            val connection = URL(SOURCE).openConnection() as HttpURLConnection
            try {
                connection.connectTimeout = 20000
                connection.readTimeout = 30000
                connection.setRequestProperty("Accept-Encoding", "identity")
                if (start > 0) connection.setRequestProperty("Range", "bytes=$start-")
                val append = when (connection.responseCode) {
                    200 -> false
                    206 -> {
                        check(connection.getHeaderField("Content-Range")?.startsWith("bytes $start-") == true)
                        true
                    }
                    else -> error("Download unavailable")
                }
                var count = if (append) start else 0L
                connection.inputStream.use { input ->
                    FileOutputStream(partial, append).use { output ->
                        val buffer = ByteArray(128 * 1024)
                        var last = -1L
                        while (count < SIZE) {
                            currentCoroutineContext().ensureActive()
                            val n = input.read(buffer)
                            check(n > 0 && count + n <= SIZE)
                            output.write(buffer, 0, n)
                            count += n
                            val percent = count * 100 / SIZE
                            if (percent != last) {
                                last = percent
                                withContext(Dispatchers.Main) { channel.invokeMethod("progress", percent.toInt()) }
                            }
                        }
                    }
                }
            } finally {
                connection.disconnect()
            }
        }
        val hash = MessageDigest.getInstance("SHA-256")
        partial.inputStream().use { input ->
            val buffer = ByteArray(128 * 1024)
            while (true) {
                currentCoroutineContext().ensureActive()
                val n = input.read(buffer)
                if (n < 0) break
                hash.update(buffer, 0, n)
            }
        }
        if (hash.digest().joinToString("") { "%02x".format(it) } != SHA) {
            partial.delete()
            error("Invalid model")
        }
        check(partial.renameTo(model))
    }

    private suspend fun generate(system: String, question: String) {
        check(Process.is64Bit() && model.length() == SIZE)
        cache.mkdirs()
        val config = EngineConfig(modelPath = model.path, backend = Backend.CPU(),
            maxNumTokens = 4096, cacheDir = cache.path)
        Engine(config).use { engine ->
            engine.initialize()
            currentCoroutineContext().ensureActive()
            val options = ConversationConfig(
                systemInstruction = Contents.of(system),
                samplerConfig = SamplerConfig(topK = 20, topP = 0.85, temperature = 0.25, seed = 0),
                maxOutputToken = 256,
                extraContext = mapOf("enable_thinking" to false),
                thinkingConfig = ThinkingConfig(enableThinking = false)
            )
            engine.createConversation(options).use { conversation ->
                try {
                    conversation.sendMessageAsync(question).collect { message ->
                        val token = message.contents.contents.filterIsInstance<Content.Text>()
                            .joinToString("") { it.text }
                        if (token.isNotEmpty()) withContext(Dispatchers.Main) {
                            channel.invokeMethod("token", token)
                        }
                    }
                } finally {
                    if (!currentCoroutineContext().isActive) conversation.cancelProcess()
                }
            }
        }
    }

    fun close() {
        channel.setMethodCallHandler(null)
        scope.cancel()
    }
}
