package com.kurdi.translate

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.ClipboardManager
import android.content.Intent
import android.graphics.PixelFormat
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.view.Gravity
import android.view.LayoutInflater
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.EditText
import android.widget.TextView
import android.widget.Toast

/**
 * خزمەتگوزاری سەر شاشە (overlay): تۆقی بچووکێک نیشان دەدات کە دەتوانیت دەقی تێدا
 * بنووسیت/لە کلیپبۆرد وەرگریت و بیگۆڕیتە سەر کوردیی سۆرانی (بێ API).
 */
class TranslateService : Service() {

    private lateinit var windowManager: WindowManager
    private var overlayView: View? = null
    private val CHANNEL_ID = "overlay_channel"
    private val NOTIF_ID = 1

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
        createNotificationChannel()
        val notification = Notification.Builder(this, CHANNEL_ID)
            .setContentTitle(getString(R.string.app_name))
            .setContentText(getString(R.string.overlay_running))
            .setSmallIcon(R.drawable.ic_notification)
            .build()
        startForeground(NOTIF_ID, notification)
        showOverlay()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID, getString(R.string.app_name), NotificationManager.IMPORTANCE_LOW
            )
            getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
        }
    }

    private fun showOverlay() {
        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            x = 0
            y = 160
        }

        val view = LayoutInflater.from(this).inflate(R.layout.overlay_bubble, null)
        overlayView = view
        windowManager.addView(view, params)

        val input = overlayView!!.findViewById<EditText>(R.id.etInput)
        val output = overlayView!!.findViewById<TextView>(R.id.tvOutput)
        val btnTranslate = overlayView!!.findViewById<Button>(R.id.btnTranslate)
        val btnClip = overlayView!!.findViewById<Button>(R.id.btnClip)
        val btnClose = overlayView!!.findViewById<Button>(R.id.btnClose)

        btnTranslate.setOnClickListener {
            val text = input.text.toString()
            if (text.isBlank()) return@setOnClickListener
            Thread {
                val result = KurdishTranslator.translate(text)
                Handler(Looper.getMainLooper()).post {
                    output.text = if (result.isBlank()) getString(R.string.translate_failed) else result
                }
            }.start()
        }

        btnClip.setOnClickListener {
            val clip = (getSystemService(CLIPBOARD_SERVICE) as ClipboardManager)
                .primaryClip?.getItemAt(0)?.text?.toString()
            if (!clip.isNullOrBlank()) input.setText(clip)
            else Toast.makeText(this, getString(R.string.empty), Toast.LENGTH_SHORT).show()
        }

        btnClose.setOnClickListener { stopSelf() }
    }

    override fun onDestroy() {
        super.onDestroy()
        overlayView?.let { windowManager.removeView(it) }
        overlayView = null
    }
}
