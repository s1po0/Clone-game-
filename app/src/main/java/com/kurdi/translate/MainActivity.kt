package com.kurdi.translate

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.widget.Button
import android.widget.EditText
import android.widget.TextView
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity

class MainActivity : AppCompatActivity() {
    private val OVERLAY_REQ = 123

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        val input = findViewById<EditText>(R.id.etInput)
        val output = findViewById<TextView>(R.id.tvOutput)
        val btnTranslate = findViewById<Button>(R.id.btnTranslate)
        val btnOverlay = findViewById<Button>(R.id.btnOverlay)

        btnTranslate.setOnClickListener {
            val text = input.text.toString()
            if (text.isBlank()) {
                Toast.makeText(this, getString(R.string.empty), Toast.LENGTH_SHORT).show()
                return@setOnClickListener
            }
            Thread {
                val res = KurdishTranslator.translate(text)
                runOnUiThread {
                    output.text = if (res.isBlank()) getString(R.string.translate_failed) else res
                }
            }.start()
        }

        btnOverlay.setOnClickListener { startOverlayIfAllowed() }
    }

    private fun startOverlayIfAllowed() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !Settings.canDrawOverlays(this)) {
            val intent = Intent(
                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                Uri.parse("package:$packageName")
            )
            startActivityForResult(intent, OVERLAY_REQ)
        } else {
            startTranslateService()
        }
    }

    private fun startTranslateService() {
        startService(Intent(this, TranslateService::class.java))
        Toast.makeText(this, getString(R.string.overlay_started), Toast.LENGTH_SHORT).show()
    }

    @Deprecated("بۆ نەزمی کۆنەکان")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == OVERLAY_REQ && Build.VERSION.SDK_INT >= Build.VERSION_CODES.M
            && Settings.canDrawOverlays(this)
        ) {
            startTranslateService()
        }
    }
}
