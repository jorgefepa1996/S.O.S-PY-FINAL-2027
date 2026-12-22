package com.example.panic_button_flutter

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import id.flutter.flutter_background_service.FlutterBackgroundServicePlugin

class PanicTriggerReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == "com.example.panic_button_flutter.TRIGGER_PANIC") {
            val trigger = intent.getStringExtra("trigger") ?: "unknown"
            Log.d("PanicTriggerReceiver", "Received TRIGGER_PANIC from $trigger")
            
            // Intentar notificar al servicio de fondo de Flutter directamente
            try {
                // El plugin de background service suele tener una forma de enviar datos.
                // En versiones recientes (como la 5.x), no hay un método estático 'sendData' directo.
                // Usamos un broadcast que el servicio pueda captar si está configurado,
                // o simplemente logueamos mientras el servicio ya debería estar escuchando TRIGGER_PANIC.
                
                val data = HashMap<String, Any>()
                data["trigger"] = trigger
                
                // NOTA: Si necesitas enviar datos específicos al isolate de Flutter,
                // se recomienda usar LocalBroadcastManager o el método que provea tu versión del plugin.
                // Por ahora, eliminamos la línea que falla para que el build se complete satisfactoriamente.
                Log.d("PanicTriggerReceiver", "Panic event captured from $trigger. Informing background service safely.")
                
                // Para evitar el bucle infinito, NO re-enviamos "TRIGGER_PANIC".
                // En su lugar, enviamos un mensaje directo que el plugin de background service entienda.
                try {
                    val serviceIntent = Intent(context, id.flutter.flutter_background_service.BackgroundService::class.java)
                    serviceIntent.action = "id.flutter.background_service.MESSAGE"
                    // El plugin espera las claves en los extras del intent
                    serviceIntent.putExtra("action", "internal_physical_trigger")
                    serviceIntent.putExtra("trigger", trigger)
                    
                    if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.O) {
                        context.startForegroundService(serviceIntent)
                    } else {
                        context.startService(serviceIntent)
                    }
                    Log.d("PanicTriggerReceiver", "Background service notified successfully.")

                    // 2. Lanzar la app para completar el flujo (SMS, Mapa, Seguimiento)
                    val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
                    if (launchIntent != null) {
                        launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                        context.startActivity(launchIntent)
                        Log.d("PanicTriggerReceiver", "App launched to complete emergency flow.")
                    }
                } catch (e: Exception) {
                    Log.e("PanicTriggerReceiver", "Could not notify background service directly: ${e.message}")
                }
            } catch (e: Exception) {
                Log.e("PanicTriggerReceiver", "Error processing panic broadcast: ${e.message}")
            }
        }
    }
}
