package com.example.panic_button_flutter

import android.accessibilityservice.AccessibilityService
import android.view.accessibility.AccessibilityEvent
import android.view.KeyEvent
import android.content.Intent
import android.util.Log

class EmergencyAccessibilityService : AccessibilityService() {

    // Requiere que ambas teclas estén físicamente presionadas a la vez.
    // La tolerancia permite que una tecla se presione unos milisegundos antes que la otra.
    private val pressedVolumeKeys = mutableSetOf<Int>()
    private val keyDownTimes = mutableMapOf<Int, Long>()
    private var chordTriggered = false

    private val CHORD_WINDOW_MS = 600L

    override fun onKeyEvent(event: KeyEvent?): Boolean {
        if (event == null) return false

        val keyCode = event.keyCode
        val isVolumeKey = keyCode == KeyEvent.KEYCODE_VOLUME_UP ||
            keyCode == KeyEvent.KEYCODE_VOLUME_DOWN

        if (!isVolumeKey) return false

        when (event.action) {
            KeyEvent.ACTION_DOWN -> {
                // Ignorar repeticiones de una tecla mantenida presionada.
                if (event.repeatCount == 0) {
                    val now = System.currentTimeMillis()
                    pressedVolumeKeys.add(keyCode)
                    keyDownTimes[keyCode] = now

                    val otherKey = if (keyCode == KeyEvent.KEYCODE_VOLUME_UP) {
                        KeyEvent.KEYCODE_VOLUME_DOWN
                    } else {
                        KeyEvent.KEYCODE_VOLUME_UP
                    }

                    val otherDownAt = keyDownTimes[otherKey]
                    val bothPressed = pressedVolumeKeys.contains(otherKey)
                    val withinChordWindow = otherDownAt != null &&
                        kotlin.math.abs(now - otherDownAt) <= CHORD_WINDOW_MS

                    if (bothPressed && withinChordWindow && !chordTriggered) {
                        chordTriggered = true
                        Log.i("EmergencyAccess", "SOS chord detected: VOLUME_UP + VOLUME_DOWN")
                        triggerEmergency()
                    }
                }
            }

            KeyEvent.ACTION_UP -> {
                pressedVolumeKeys.remove(keyCode)
                keyDownTimes.remove(keyCode)

                // El siguiente intento solo se habilita cuando ambas teclas se soltaron.
                if (pressedVolumeKeys.isEmpty()) {
                    chordTriggered = false
                }
            }
        }

        // No interceptar el comportamiento normal de volumen.
        return false
    }

    private fun triggerEmergency() {
        val intent = Intent("com.example.panic_button_flutter.TRIGGER_PANIC")
        intent.putExtra("trigger", "volume_up_down_chord")
        intent.setPackage("com.example.panic_button_flutter")
        sendBroadcast(intent)
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        // No se inspecciona contenido de pantalla ni eventos ajenos al atajo físico.
    }

    override fun onInterrupt() {
        pressedVolumeKeys.clear()
        keyDownTimes.clear()
        chordTriggered = false
    }
}
