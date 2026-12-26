# Fase 6 — Paso 15: captura local de evidencias ciudadanas

## Implementado en código
- Nueva preferencia previa al SOS: sin captura, solo audio, solo video o audio+video.
- Las solicitudes de permisos de cámara/micrófono ocurren al configurar la preferencia, no durante la activación de SOS.
- El SOS registra primero la emergencia localmente y dispara la captura sin esperar GPS, red ni geocodificación.
- Audio-only usa grabador AAC; video usa cámara trasera a resolución media; audio+video habilita audio en la grabación de video.
- Los archivos se guardan en el directorio privado de soporte de la app, separados por emergencia.
- Se guarda metadata local con UID del ciudadano, emergencia, modo, fechas, tamaño, ruta, estado y `uploadConsent: ask`.
- La pantalla muestra indicador visible de captura; para video presenta vista previa. El ciudadano puede detenerla manualmente.
- Cerrar la emergencia detiene la captura. Si la app pasa a segundo plano, se detiene por privacidad y limitaciones de cámara/micrófono de Android/iOS; al volver, puede reintentarse.
- Al reiniciar la app se recupera metadata de archivos de una grabación interrumpida cuando el archivo existe.
- No se suben archivos automáticamente.

## Permisos añadidos
- Android: cámara y micrófono.
- iOS: `NSCameraUsageDescription` y `NSMicrophoneUsageDescription` explican el uso durante SOS.

## Límites
- La carga al centro de monitoreo con confirmación del ciudadano (`ask`) se implementará en el siguiente paso; esta fase solo guarda localmente y marca el consentimiento como pendiente de preguntar.
- No se ha compilado Flutter ni probado la captura en dispositivos físicos porque Flutter/Dart no están instalados en este entorno.
- Si el sistema operativo termina el proceso durante la grabación, el archivo puede quedar incompleto; se conserva metadata de recuperación si existe un archivo utilizable.
- La captura no se mantiene oculta ni sigue grabando al pasar la app a segundo plano; se detiene explícitamente por privacidad.
