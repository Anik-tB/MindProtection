package com.mindprotection.mind_protection

import android.app.Activity
import android.content.Intent
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Bundle
import android.text.format.DateFormat
import android.view.Gravity
import android.view.View
import android.view.ViewGroup.LayoutParams.MATCH_PARENT
import android.view.ViewGroup.LayoutParams.WRAP_CONTENT
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import android.window.OnBackInvokedDispatcher
import java.util.Date

/** The page that covers a blocked app. Leaving it always leads to the home screen. */
class BlockerOverlayActivity : Activity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            onBackInvokedDispatcher.registerOnBackInvokedCallback(OnBackInvokedDispatcher.PRIORITY_DEFAULT) { goHome() }
        }
        show()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        show()
    }

    private fun show() {
        val app = intent.getStringExtra(APP_NAME) ?: getString(R.string.block_this_app)
        val reason = intent.getStringExtra(REASON).orEmpty()
        val until = intent.getLongExtra(UNTIL, 0L)

        val column = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(dp(32), dp(48), dp(32), dp(48))
        }
        column.addView(text(getString(R.string.block_title, app), 26f, WHITE, bold = true))
        column.addView(text(reason, 16f, GREEN, top = 12))
        if (until > 0L) {
            val time = DateFormat.getTimeFormat(this).format(Date(until))
            column.addView(text(getString(R.string.block_until, time), 15f, GREY, top = 6))
        }
        column.addView(text(getString(R.string.block_hint), 15f, GREY, top = 24))
        column.addView(button(getString(R.string.block_home), GREEN, INK, 32) { goHome() })
        column.addView(button(getString(R.string.block_open_app), CARD, WHITE, 12) {
            startActivity(Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
            finish()
        })
        setContentView(ScrollView(this).apply {
            setBackgroundColor(INK)
            isFillViewport = true
            addView(column, LinearLayout.LayoutParams(MATCH_PARENT, MATCH_PARENT))
        })
    }

    private fun goHome() {
        startActivity(Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        finish()
    }

    @Deprecated("Used up to Android 12")
    override fun onBackPressed() = goHome()

    private fun dp(value: Int) = (value * resources.displayMetrics.density).toInt()

    private fun text(value: String, size: Float, color: Int, top: Int = 0, bold: Boolean = false) = TextView(this).apply {
        text = value
        textSize = size
        setTextColor(color)
        gravity = Gravity.CENTER
        if (bold) typeface = Typeface.DEFAULT_BOLD
        layoutParams = LinearLayout.LayoutParams(MATCH_PARENT, WRAP_CONTENT).apply { topMargin = dp(top) }
    }

    private fun button(label: String, fill: Int, ink: Int, top: Int, action: () -> Unit): View = Button(this).apply {
        text = label
        isAllCaps = false
        textSize = 16f
        setTextColor(ink)
        minHeight = dp(52)
        background = GradientDrawable().apply {
            cornerRadius = dp(16).toFloat()
            setColor(fill)
        }
        layoutParams = LinearLayout.LayoutParams(MATCH_PARENT, WRAP_CONTENT).apply { topMargin = dp(top) }
        setOnClickListener { action() }
    }

    companion object {
        const val APP_NAME = "app_name"
        const val REASON = "reason"
        const val UNTIL = "until"
        private const val INK = 0xFF070A14.toInt()
        private const val CARD = 0xFF1B2236.toInt()
        private const val GREEN = 0xFF00F5A0.toInt()
        private const val WHITE = 0xFFFFFFFF.toInt()
        private const val GREY = 0xFFB4BCCB.toInt()
    }
}
