package com.azazelyash.flowfi

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.telephony.SmsMessage
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel

/**
 * Intercepts incoming SMS broadcasts from Android and invokes the Dart
 * handleBackgroundIncomingSms entry point via a headless FlutterEngine.
 *
 * Allows bank/financial SMS to be auto-parsed and saved to Hive even when
 * the app is completely closed or backgrounded.
 */
class SmsReceiver : BroadcastReceiver() {

    companion object {
        const val CHANNEL = "com.azazelyash.flowfi/sms_background"
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != "android.provider.Telephony.SMS_RECEIVED") return

        val bundle = intent.extras ?: return
        val pdus = bundle.get("pdus") as? Array<*> ?: return
        val format = bundle.getString("format") ?: "3gpp"

        // Concatenate all PDU parts into a single message body
        val messages = pdus.mapNotNull { pdu ->
            val bytes = pdu as? ByteArray ?: return@mapNotNull null
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                SmsMessage.createFromPdu(bytes, format)
            } else {
                @Suppress("DEPRECATION")
                SmsMessage.createFromPdu(bytes)
            }
        }

        val fullBody = messages.joinToString("") { it.messageBody }
        if (fullBody.isBlank()) return

        val timestampMillis = messages.firstOrNull()?.timestampMillis ?: System.currentTimeMillis()

        // Spin up a headless FlutterEngine to run the Dart background isolate
        val engine = FlutterEngine(context.applicationContext)
        engine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint.createDefault()
        )

        val channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
        channel.invokeMethod(
            "handleSms",
            mapOf(
                "body" to fullBody,
                "timestamp" to timestampMillis
            )
        )
    }
}
