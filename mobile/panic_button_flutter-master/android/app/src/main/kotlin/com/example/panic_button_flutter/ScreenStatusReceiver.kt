package com.example.panic_button_flutter

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

class ScreenStatusReceiver : BroadcastReceiver() {

    companion object {
        private var toggleCount = 0
        private var lastToggleTime: Long = 0
        private const val THRESHOLD = 10000 // 10 seconds
        private const val REQUIRED_TOGGLES = 5
    }

    override fun onReceive(context: Context?, intent: Intent?) {
        if (intent?.action == Intent.ACTION_SCREEN_ON || intent?.action == Intent.ACTION_SCREEN_OFF) {
            val currentTime = System.currentTimeMillis()
            
            if (currentTime - lastToggleTime < THRESHOLD) {
                toggleCount++
            } else {
                toggleCount = 1
            }
            
            lastToggleTime = currentTime
            Log.d("ScreenStatusReceiver", "Screen toggle count: $toggleCount")

            if (toggleCount >= REQUIRED_TOGGLES) {
                triggerEmergency(context)
                toggleCount = 0 // Reset
            }
        }
    }

    private fun triggerEmergency(context: Context?) {
        Log.d("ScreenStatusReceiver", "!!! EMERGENCY TRIGGERED BY SCREEN TOGGLES !!!")
        val triggerIntent = Intent("com.example.panic_button_flutter.TRIGGER_PANIC")
        triggerIntent.putExtra("trigger", "physical_power_button")
        context?.sendBroadcast(triggerIntent)
    }
}
