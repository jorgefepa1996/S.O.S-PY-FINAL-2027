# Aislamiento de respuestas y tokens entre sesiones policiales

La comprobación anterior de UID no distinguía dos sesiones sucesivas de la
misma cuenta. Si el agente cerraba sesión y volvía a conectarse con el mismo
UID antes de que una solicitud HTTP o renovación de token terminara, aquella
operación anterior podía superar la comprobación.

Este cambio limita dicho riesgo en PoliceSession y PoliceApiClient:
- Una generación de sesión compartida por los wrappers del mismo FirebaseAuth
  cambia al empezar el login o logout administrado por PoliceSession.
- Las renovaciones de token y solicitudes REST capturan UID y generación;
  se rechazan si la sesión se modificó antes o durante la operación.
- Durante una transición bloquea nuevas capturas; no cambia contratos API,
  credenciales, ni configura Firebase externo.
- Se prueban respuestas tardías y renovaciones tras logout con el mismo UID,
  además de las pruebas existentes de cambio de agente y redirecciones.

Es una protección del cliente REST y la obtención del token, no una revocación
de tokens ya enviados al servidor ni una certificación del ciclo de vida de
todos los servicios. Quedan pendientes las pruebas físicas y la configuración
institucional; la CI ejecuta Flutter analyze, tests y compilación Android.
