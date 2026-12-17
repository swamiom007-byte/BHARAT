package in.bharat.bharat_ai

import android.Manifest
import android.content.ContentValues
import android.content.pm.PackageManager
import android.media.MediaCodec
import android.media.MediaCodecInfo
import android.media.MediaFormat
import android.media.MediaMuxer
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.provider.MediaStore
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.view.Surface
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream
import java.io.RandomAccessFile

class MainActivity : FlutterActivity() {
    private val channelName = "in.bharat.ai/offline_media"
    @Volatile private var audioRecording = false
    private var recorder: AudioRecord? = null
    private var recordingThread: Thread? = null
    private var recordingFile: File? = null
    private val maximumRecordingMs = 120_000L

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "saveBytes" -> {
                            val name = call.argument<String>("name") ?: error("Missing output name")
                            val mime = call.argument<String>("mime") ?: "application/octet-stream"
                            val bytes = call.argument<ByteArray>("bytes") ?: error("Missing file contents")
                            result.success(saveBytes(name, mime, bytes))
                        }
                        "createVideo" -> {
                            val title = call.argument<String>("title") ?: "Bharat AI"
                            val prompt = call.argument<String>("prompt") ?: ""
                            Thread {
                                try {
                                    val file = File(cacheDir, "bharat-${System.currentTimeMillis()}.mp4")
                                    renderStoryVideo(file, title, prompt)
                                    val download = saveFile(
                                        file,
                                        "bharat-video-${System.currentTimeMillis()}.mp4",
                                        "video/mp4"
                                    )
                                    runOnUiThread { result.success(download) }
                                } catch (error: Exception) {
                                    runOnUiThread {
                                        result.error(
                                            "LOCAL_VIDEO_ERROR",
                                            error.message ?: "Offline video export failed",
                                            null
                                        )
                                    }
                                }
                            }.apply {
                                name = "bharat-offline-video-render"
                                start()
                            }
                        }
                        "startVoiceRecording" -> startVoiceRecording(result)
                        "stopVoiceRecording" -> stopVoiceRecording(result)
                        "listenOffline" -> listenOffline(
                            call.argument<String>("language") ?: "en-IN",
                            result
                        )
                        "readLocalFile" -> {
                            val path = call.argument<String>("path") ?: error("Missing local file path")
                            val file = File(path)
                            check(file.isFile && file.canonicalPath.startsWith(cacheDir.canonicalPath + File.separator)) {
                                "Only app-private recordings can be read"
                            }
                            result.success(file.readBytes())
                        }
                        else -> result.notImplemented()
                    }
                } catch (error: Exception) {
                    result.error("LOCAL_MEDIA_ERROR", error.message ?: "Local media operation failed", null)
                }
            }
    }

    private fun saveBytes(name: String, mime: String, bytes: ByteArray): String {
        val safeName = name.replace(Regex("[^A-Za-z0-9._-]"), "_")
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val values = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, safeName)
                put(MediaStore.MediaColumns.MIME_TYPE, mime)
                put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS + "/BharatAI")
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }
            val collection = when {
                mime.startsWith("image/") -> MediaStore.Images.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
                mime.startsWith("video/") -> MediaStore.Video.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
                else -> MediaStore.Downloads.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
            }
            val uri = contentResolver.insert(collection, values) ?: error("Could not create download")
            try {
                contentResolver.openOutputStream(uri)?.use { it.write(bytes) } ?: error("Could not write download")
                values.clear()
                values.put(MediaStore.MediaColumns.IS_PENDING, 0)
                contentResolver.update(uri, values, null, null)
                return uri.toString()
            } catch (error: Exception) {
                contentResolver.delete(uri, null, null)
                throw error
            }
        }
        val directory = getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS) ?: filesDir
        val output = File(directory, safeName)
        FileOutputStream(output).use { it.write(bytes) }
        return output.absolutePath
    }

    private fun saveFile(source: File, name: String, mime: String, deleteSource: Boolean = true): String {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val values = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, name)
                put(MediaStore.MediaColumns.MIME_TYPE, mime)
                put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS + "/BharatAI")
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }
            val collection = if (mime.startsWith("video/")) {
                MediaStore.Video.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
            } else {
                MediaStore.Downloads.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
            }
            val uri = contentResolver.insert(collection, values) ?: error("Could not create download")
            try {
                contentResolver.openOutputStream(uri)?.use { output ->
                    FileInputStream(source).use { input -> input.copyTo(output) }
                } ?: error("Could not write download")
                values.clear()
                values.put(MediaStore.MediaColumns.IS_PENDING, 0)
                contentResolver.update(uri, values, null, null)
                return uri.toString()
            } catch (error: Exception) {
                contentResolver.delete(uri, null, null)
                throw error
            } finally {
                if (deleteSource) source.delete()
            }
        }
        val directory = getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS) ?: filesDir
        val output = File(directory, name)
        FileInputStream(source).use { input ->
            FileOutputStream(output).use { destination -> input.copyTo(destination) }
        }
        if (deleteSource) source.delete()
        return output.absolutePath
    }

    private fun startVoiceRecording(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
            checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED
        ) {
            requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), 1407)
            result.error("MIC_PERMISSION_REQUIRED", "Allow microphone access, then tap record again.", null)
            return
        }
        if (recorder != null) {
            result.error("RECORDING_ACTIVE", "A voice recording is already active.", null)
            return
        }
        val sampleRate = 44100
        val bufferSize = AudioRecord.getMinBufferSize(
            sampleRate,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT
        )
        check(bufferSize > 0) { "This device cannot start local audio recording" }
        val audioRecord = AudioRecord(
            MediaRecorder.AudioSource.MIC,
            sampleRate,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT,
            maxOf(bufferSize, sampleRate / 2)
        )
        check(audioRecord.state == AudioRecord.STATE_INITIALIZED) { "Microphone recorder could not initialize" }
        val output = File(cacheDir, "bharat-voice-${System.currentTimeMillis()}.wav")
        RandomAccessFile(output, "rw").use { file ->
            file.setLength(0)
            file.write(ByteArray(44))
        }
        recorder = audioRecord
        recordingFile = output
        audioRecord.startRecording()
        audioRecording = true
        recordingThread = Thread {
            val buffer = ByteArray(maxOf(bufferSize, 8192))
            val startedAt = android.os.SystemClock.elapsedRealtime()
            FileOutputStream(output, true).use { stream ->
                while (audioRecording &&
                    android.os.SystemClock.elapsedRealtime() - startedAt < maximumRecordingMs
                ) {
                    val count = audioRecord.read(buffer, 0, buffer.size)
                    if (count > 0) stream.write(buffer, 0, count)
                }
                audioRecording = false
            }
        }.apply {
            name = "bharat-local-audio-recording"
            start()
        }
        result.success(true)
    }

    private fun listenOffline(language: String, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            result.error("OFFLINE_VOICE_UNAVAILABLE", "On-device voice recognition requires Android 12 or newer.", null)
            return
        }
        if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), 1407)
            result.error("MIC_PERMISSION_REQUIRED", "Allow microphone access, then try the offline voice command again.", null)
            return
        }
        if (!SpeechRecognizer.isOnDeviceRecognitionAvailable(this)) {
            result.error(
                "OFFLINE_VOICE_UNAVAILABLE",
                "This phone has no on-device speech recognition service installed. No online recognition fallback is used.",
                null
            )
            return
        }
        val recognizer = SpeechRecognizer.createOnDeviceSpeechRecognizer(this)
        val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
            putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
            putExtra(RecognizerIntent.EXTRA_LANGUAGE, language)
            putExtra(RecognizerIntent.EXTRA_PREFER_OFFLINE, true)
            putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)
        }
        recognizer.setRecognitionListener(object : RecognitionListener {
            private var completed = false

            private fun fail(code: String, message: String) {
                if (completed) return
                completed = true
                recognizer.destroy()
                result.error(code, message, null)
            }

            override fun onResults(results: Bundle?) {
                if (completed) return
                val phrase = results
                    ?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                    ?.firstOrNull()
                    ?.trim()
                completed = true
                recognizer.destroy()
                if (phrase.isNullOrEmpty()) {
                    result.error("NO_SPEECH", "No speech was recognized on-device.", null)
                } else {
                    result.success(phrase)
                }
            }

            override fun onError(error: Int) {
                fail("VOICE_RECOGNITION_ERROR", "Offline voice recognition failed (code $error).")
            }

            override fun onReadyForSpeech(params: Bundle?) = Unit
            override fun onBeginningOfSpeech() = Unit
            override fun onRmsChanged(rmsdB: Float) = Unit
            override fun onBufferReceived(buffer: ByteArray?) = Unit
            override fun onEndOfSpeech() = Unit
            override fun onPartialResults(partialResults: Bundle?) = Unit
            override fun onEvent(eventType: Int, params: Bundle?) = Unit
        })
        recognizer.startListening(intent)
    }

    private fun stopVoiceRecording(result: MethodChannel.Result) {
        val active = recorder ?: error("No active voice recording")
        val file = recordingFile ?: error("Recording file is missing")
        audioRecording = false
        runCatching { active.stop() }
        recordingThread?.join(3000)
        check(recordingThread?.isAlive != true) { "Microphone did not stop cleanly" }
        active.release()
        recorder = null
        recordingThread = null
        recordingFile = null
        check(file.length() > 44) { "No microphone audio was recorded" }
        writeWavHeader(file)
        val download = saveFile(
            file,
            "bharat-voice-${System.currentTimeMillis()}.wav",
            "audio/wav",
            deleteSource = false
        )
        result.success(mapOf("download" to download, "localPath" to file.absolutePath))
    }

    private fun writeWavHeader(file: File) {
        val dataSize = (file.length() - 44).coerceAtLeast(0)
        val header = java.nio.ByteBuffer.allocate(44).order(java.nio.ByteOrder.LITTLE_ENDIAN).apply {
            put("RIFF".toByteArray(Charsets.US_ASCII))
            putInt((36 + dataSize).toInt())
            put("WAVE".toByteArray(Charsets.US_ASCII))
            put("fmt ".toByteArray(Charsets.US_ASCII))
            putInt(16)
            putShort(1)
            putShort(1)
            putInt(44100)
            putInt(88200)
            putShort(2)
            putShort(16)
            put("data".toByteArray(Charsets.US_ASCII))
            putInt(dataSize.toInt())
        }.array()
        RandomAccessFile(file, "rw").use { output ->
            output.seek(0)
            output.write(header)
        }
    }

    private fun renderStoryVideo(output: File, title: String, prompt: String) {
        val width = 720
        val height = 1280
        val framesPerSecond = 24
        val frameCount = framesPerSecond * 5
        val format = MediaFormat.createVideoFormat(MediaFormat.MIMETYPE_VIDEO_AVC, width, height).apply {
            setInteger(MediaFormat.KEY_COLOR_FORMAT, MediaCodecInfo.CodecCapabilities.COLOR_FormatSurface)
            setInteger(MediaFormat.KEY_BIT_RATE, 2_500_000)
            setInteger(MediaFormat.KEY_FRAME_RATE, framesPerSecond)
            setInteger(MediaFormat.KEY_I_FRAME_INTERVAL, 1)
        }

        val encoder = MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_VIDEO_AVC)
        encoder.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
        val surface = encoder.createInputSurface()
        val muxer = MediaMuxer(output.absolutePath, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
        encoder.start()

        var muxerStarted = false
        var trackIndex = -1
        var sawEndOfStream = false
        val bufferInfo = MediaCodec.BufferInfo()
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)

        fun drainEncoder(endOfStream: Boolean) {
            if (endOfStream) encoder.signalEndOfInputStream()
            while (true) {
                val index = encoder.dequeueOutputBuffer(bufferInfo, 10_000)
                when {
                    index == MediaCodec.INFO_TRY_AGAIN_LATER -> {
                        if (!endOfStream) return
                    }
                    index == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {
                        check(!muxerStarted) { "Encoder changed output format twice" }
                        trackIndex = muxer.addTrack(encoder.outputFormat)
                        muxer.start()
                        muxerStarted = true
                    }
                    index >= 0 -> {
                        val encoded = encoder.getOutputBuffer(index) ?: error("Encoder output buffer missing")
                        if (bufferInfo.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG != 0) bufferInfo.size = 0
                        if (bufferInfo.size > 0) {
                            check(muxerStarted) { "Video encoder did not initialize output" }
                            encoded.position(bufferInfo.offset)
                            encoded.limit(bufferInfo.offset + bufferInfo.size)
                            muxer.writeSampleData(trackIndex, encoded, bufferInfo)
                        }
                        sawEndOfStream = bufferInfo.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0
                        encoder.releaseOutputBuffer(index, false)
                        if (sawEndOfStream) return
                    }
                }
            }
        }

        try {
            for (frame in 0 until frameCount) {
                val canvas: Canvas = surface.lockCanvas(null)
                try {
                    drawScene(canvas, paint, width, height, title, prompt, frame.toFloat() / frameCount)
                } finally {
                    surface.unlockCanvasAndPost(canvas)
                }
                drainEncoder(false)
                Thread.sleep(1000L / framesPerSecond)
            }
            drainEncoder(true)
            check(sawEndOfStream && muxerStarted) { "Video export did not finish" }
        } finally {
            if (muxerStarted) muxer.stop()
            muxer.release()
            surface.release()
            encoder.stop()
            encoder.release()
        }
    }

    private fun drawScene(canvas: Canvas, paint: Paint, width: Int, height: Int, title: String, prompt: String, progress: Float) {
        val colors = intArrayOf(Color.rgb(23, 35, 62), Color.rgb(27, 74, 90), Color.rgb(33, 99, 85))
        val gradient = android.graphics.LinearGradient(
            0f, 0f, width.toFloat(), height.toFloat(),
            colors, null, android.graphics.Shader.TileMode.CLAMP
        )
        paint.shader = gradient
        canvas.drawRect(0f, 0f, width.toFloat(), height.toFloat(), paint)
        paint.shader = null

        paint.color = Color.argb(36, 255, 255, 255)
        val driftX = width * (.35f + .12f * kotlin.math.sin(progress * Math.PI * 2).toFloat())
        canvas.drawCircle(driftX, height * .32f, 160f, paint)
        paint.color = Color.argb(22, 255, 255, 255)
        canvas.drawCircle(width * .78f, height * .62f, 245f, paint)

        paint.color = Color.rgb(245, 163, 83)
        canvas.drawRoundRect(RectF(56f, 108f, 184f, 120f), 6f, 6f, paint)

        paint.color = Color.WHITE
        paint.textSize = 25f
        paint.typeface = android.graphics.Typeface.create("sans-serif-medium", android.graphics.Typeface.NORMAL)
        canvas.drawText("BHARAT AI  •  OFFLINE CREATION", 56f, 174f, paint)

        paint.textSize = 66f
        paint.typeface = android.graphics.Typeface.create("sans-serif", android.graphics.Typeface.BOLD)
        drawWrappedText(canvas, paint, title.take(90), 56f, height * .46f, width - 112f, 78f, 3)

        paint.color = Color.rgb(225, 233, 241)
        paint.textSize = 32f
        paint.typeface = android.graphics.Typeface.create("sans-serif", android.graphics.Typeface.NORMAL)
        drawWrappedText(canvas, paint, prompt.take(220), 56f, height * .63f, width - 112f, 44f, 5)

        paint.color = Color.argb(175, 255, 255, 255)
        canvas.drawRoundRect(RectF(56f, height - 90f, width - 56f, height - 80f), 5f, 5f, paint)
        paint.color = Color.rgb(242, 138, 54)
        canvas.drawRoundRect(RectF(56f, height - 90f, 56f + (width - 112f) * progress, height - 80f), 5f, 5f, paint)
    }

    private fun drawWrappedText(canvas: Canvas, paint: Paint, text: String, x: Float, y: Float, maxWidth: Float, lineHeight: Float, maxLines: Int) {
        var cursorY = y
        var line = ""
        var lines = 0
        for (word in text.split(Regex("\\s+"))) {
            val candidate = if (line.isEmpty()) word else "$line $word"
            if (paint.measureText(candidate) > maxWidth && line.isNotEmpty()) {
                canvas.drawText(line, x, cursorY, paint)
                cursorY += lineHeight
                lines++
                if (lines >= maxLines) return
                line = word
            } else {
                line = candidate
            }
        }
        if (line.isNotEmpty() && lines < maxLines) canvas.drawText(line, x, cursorY, paint)
    }

    override fun onDestroy() {
        audioRecording = false
        recordingThread?.join(500)
        recorder?.let { active ->
            runCatching { active.stop() }
            active.release()
        }
        recorder = null
        super.onDestroy()
    }
}
