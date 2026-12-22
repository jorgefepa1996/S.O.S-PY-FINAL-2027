package py.sospy.ciudadana

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

/** Internal-only receiver invoked by the app widget's immutable PendingIntent. */
class PanicWidgetActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != "py.sospy.ciudadana.ACTION_WIDGET_PANIC") return

        val panicIntent = Intent("py.sospy.ciudadana.TRIGGER_PANIC").apply {
            putExtra("trigger", "android_widget")
            setPackage(context.packageName)
        }
        context.sendBroadcast(panicIntent)

        val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
        launchIntent?.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        if (launchIntent != null) context.startActivity(launchIntent)
        Log.d("PanicWidgetAction", "Widget panic action forwarded internally")
    }
}
