Roadmap de Mejoras: Flutter App - Mobile

1. Lógica de Gestión de Emergencias (UX/UI)

Diferenciación de Cierre (Lado Usuario): Al presionar el botón de "Desactivar", el sistema debe desplegar un selector para que el usuario especifique si la emergencia fue Resuelta o Cancelada. Se debe eliminar la lógica actual que marca toda desactivación como "Cancelada" por defecto.

Sistema de Confirmación Persistente: Ante solicitudes de Resolución o Cancelación enviadas desde el Command Center, la app debe implementar un flujo de notificaciones insistentes. El objetivo es garantizar que el usuario valide el estado de la alerta antes de que se cierre definitivamente.

Redefinición Visual del "Refuerzo":

Cambio de Concepto: Migrar de "Pedido de Refuerzo" a "Ping de Alerta/Prioridad" (notificación de situación en campo).

Rediseño de Botón: * Aplicar un degradado entre Verde y Cian, o un color Verde Lima sólido.

Eliminar el icono del botón.

Estilizar el texto con fuente en color Blanco para mejorar el contraste.

2. Comunicaciones de Emergencia (Automatización)

Envío de SMS en Segundo Plano: Implementar un servicio que, al activarse una emergencia, envíe automáticamente mensajes de texto (SMS) a la lista de contactos de confianza.

Requerimiento Técnico: El proceso debe ejecutarse "por debajo" (en segundo plano), sin que el usuario tenga que interactuar con la app de mensajería nativa del teléfono.

Contenido: El mensaje debe incluir la alerta y, preferiblemente, la ubicación actual del usuario.

3. Geolocalización y Datos de Firebase

Enriquecimiento de Geocodificación: Implementar lógica de Reverse Geocoding para extraer automáticamente:

Barrio / Zona.

Ciudad / Jurisdicción.

Referencias cercanas (si no hay, concatenar los nombres de las calles).

Persistencia de Ubicación: Asegurar que estos datos enriquecidos se envíen correctamente a la base de datos de Firebase junto con la alerta.

4. Perfil de Usuario y Seguridad

Validación de Datos de Contacto: Incluir un campo obligatorio de Correo Electrónico en el perfil del usuario. Este dato debe sincronizarse y ser visible para el operador en el Command Center.

Optimización de Autenticación Biométrica: En la pantalla de Login, si el usuario tiene habilitada la seguridad biométrica (Huella/FaceID), el sistema debe disparar automáticamente el sensor al detectar un clic o foco en el campo de contraseña.

5. Cronología de Desarrollo

Fecha de referencia: Domingo, 15 de marzo de 2026.