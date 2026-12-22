package com.example.panic_button_flutter

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.RemoteViews
import android.app.PendingIntent
import android.content.Intent
import android.util.Log

class PanicWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    private fun updateAppWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int
    ) {
        val views = RemoteViews(context.packageName, R.layout.panic_widget)
        
        // 1. Leer estado desde SharedPreferences de Flutter
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val activeEmergencyId = prefs.getString("flutter.activeEmergencyId", null)
        val isEmergencyActive = activeEmergencyId != null && activeEmergencyId != "null" && activeEmergencyId.isNotEmpty()

        // 2. Actualizar UI según el estado
        if (isEmergencyActive) {
            views.setImageViewResource(R.id.widget_status_dot, R.drawable.widget_dot_red)
            views.setTextViewText(R.id.widget_status_text, "EMERGENCIA ACTIVA")
            views.setTextColor(R.id.widget_status_text, android.graphics.Color.parseColor("#DC2626"))
        } else {
            views.setImageViewResource(R.id.widget_status_dot, R.drawable.widget_dot_cyan)
            views.setTextViewText(R.id.widget_status_text, "PROTECCIÓN ACTIVA")
            views.setTextColor(R.id.widget_status_text, android.graphics.Color.parseColor("#94A3B8"))
        }

        // 3. Intent para disparar el pánico
        val intent = Intent(context, PanicWidgetActionReceiver::class.java).apply {
            action = "com.example.panic_button_flutter.ACTION_WIDGET_PANIC"
        }
        
        val pendingIntent = PendingIntent.getBroadcast(
            context,
            0,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        
        views.setOnClickPendingIntent(R.id.widget_panic_button, pendingIntent)
        
        appWidgetManager.updateAppWidget(appWidgetId, views)
    }

}
