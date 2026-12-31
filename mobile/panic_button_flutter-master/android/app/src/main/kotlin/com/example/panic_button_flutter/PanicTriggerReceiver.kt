package py.sospy.ciudadana

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log
import id.flutter.flutter_background_service.BackgroundService

class PanicTriggerReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != "py.sospy.ciudadana.TRIGGER_PANIC") return

        val trigger = intent.getStringExtra("trigger") ?: "unknown"
        Log.d("PanicTriggerReceiver", "Received TRIGGER_PANIC from $trigger")

        // FlutterBackgroundService 5.x ignora extras arbitrarios en onStartCommand.
        // Guardamos el gatillo con las claves del plugin SharedPreferences antes
        // de iniciar el isolate; el servicio Dart lo consume con TTL de 30 segundos.
        val preferences = context.getSharedPreferences(
            "FlutterSharedPreferences",
            Context.MODE_PRIVATE
        )
        val saved = preferences.edit()
            .putString("flutter.pending_physical_trigger", trigger)
            .putLong("flutter.pending_physical_trigger_at", System.currentTimeMillis())
            .commit()

        if (!saved) {
            Log.e("PanicTriggerReceiver", "Could not persist physical trigger")
            return
        }

        try {
            val serviceIntent = Intent(context, BackgroundService::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(serviceIntent)
            } else {
                context.startService(serviceIntent)
            }
            Log.d("PanicTriggerReceiver", "Background SOS service requested.")
        } catch (error: Exception) {
            Log.e("PanicTriggerReceiver", "Could not start SOS service: ${error.message}")
        }

        // No abrir la interfaz ni emitir sonido: la activación física es discreta.
    }
}
