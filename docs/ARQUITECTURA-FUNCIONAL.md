# Arquitectura funcional — identidad biométrica y búsqueda asistida

**Proyecto:** S.O.S-PY-FINAL-2027  
**Estado:** requisito funcional confirmado por el responsable del proyecto el 22-12-2026. **No implica que esté implementado, integrado, autorizado para producción ni validado.**

## 1. Objetivo

Definir un módulo institucional de apoyo a la búsqueda de personas desaparecidas y a la identificación de personas sujetas a órdenes judiciales vigentes. El módulo debe asistir a operadores autorizados de la Policía Nacional y mantener la decisión operativa bajo responsabilidad humana.

## 2. Alta y registro del ciudadano

El flujo de registro previsto contempla:

1. Captura del frente y dorso de la cédula de identidad.
2. Captura de selfie y prueba de vida mediante acciones guiadas (por ejemplo, guiñar un ojo, abrir la boca o mirar hacia los costados).
3. Grabación de una frase indicada por el sistema para obtener una muestra de voz.
4. Validación y vinculación de los datos con la cuenta del usuario.
5. Generación y almacenamiento protegido de plantillas/representaciones biométricas faciales y de voz asociadas al registro de identidad.

La cédula es el identificador de consulta inicial. Las plantillas biométricas son datos derivados para comparación mediante algoritmos compatibles; no son códigos que una cámara o un micrófono puedan detectar o leer directamente.

La captura, el uso, la conservación y la eventual eliminación de documentos, imágenes, audio y plantillas requieren información clara al titular, controles de acceso y una base jurídica válida para cada finalidad.

## 3. Búsqueda dirigida desde el Dashboard

El operador autorizado introduce el número de cédula de la persona buscada. El backend consulta el registro correspondiente y, cuando exista habilitación para esa finalidad, recupera las plantillas biométricas necesarias para una búsqueda dirigida.

Finalidades contempladas:
- búsqueda y localización de personas reportadas como desaparecidas;
- apoyo a la identificación de personas respecto de las cuales exista una orden judicial vigente.

La consulta debe registrar el usuario operador, motivo, expediente o referencia de la búsqueda, fecha/hora, fuentes consultadas y resultado. Los permisos deben limitar qué operadores pueden iniciar búsquedas y qué datos pueden visualizar.

## 4. Fuentes de imágenes y audio

Se contemplan dos grupos de fuentes, siempre sujetos a acceso legítimo y técnicamente disponible:

- **Infraestructura policial:** cámaras y sistemas de audio de la Policía Nacional cuya consulta esté habilitada para el caso y finalidad correspondientes.
- **Dispositivos móviles participantes:** cámaras y micrófonos de teléfonos que participen en el sistema mediante una función visible, permisos del sistema operativo y consentimiento o habilitación jurídica aplicable.

La participación de teléfonos móviles no significa vigilancia continua, escucha permanente ni activación remota silenciosa. No se presupone acceso universal a cámaras o micrófonos de terceros. Cada integración debe definir origen, responsable, alcance, permisos, finalidad, período de uso y trazabilidad.

## 5. Análisis asistido por S.O.S.PY AI

La IA puede coordinar el análisis de material autorizado y generar **posibles coincidencias**:

- comparación facial entre imágenes compatibles y la plantilla facial registrada;
- comparación de voz entre audio compatible y la plantilla vocal registrada;
- puntuación o nivel de similitud, calidad de la muestra y limitaciones;
- referencia a la fuente y al contexto de obtención de cada evidencia.

Una puntuación no equivale a identificación cierta. Deben medirse y documentarse falsos positivos y falsos negativos, calibrarse umbrales para el contexto real y contemplarse muestras insuficientes o condiciones adversas. Si la evidencia no alcanza calidad suficiente, el resultado debe ser inconcluso, no una coincidencia afirmativa.

## 6. Confirmación humana y límites operativos

El Dashboard presenta las coincidencias candidatas al operador. El operador revisa la evidencia y registra una de estas decisiones: confirmar para verificación posterior, descartar o dejar como inconclusa/requiere revisión.

La IA no confirma identidades por sí sola, no emite órdenes, no dispone detenciones ni activa respuestas coercitivas. Una coincidencia biométrica no constituye por sí sola prueba concluyente ni sustituye los procedimientos policiales y judiciales aplicables.

## 7. Seguridad, gobernanza y condiciones previas

Antes de habilitar el módulo en un entorno real se deben definir y validar, con las autoridades y asesoría jurídica competentes:

- competencia institucional, finalidad y base jurídica para cada tratamiento y consulta;
- autorizaciones y acuerdos de acceso a cámaras, audio y fuentes móviles;
- información al titular, consentimiento cuando corresponda y mecanismos de ejercicio de derechos;
- roles, autenticación reforzada, mínimo privilegio y segregación de funciones;
- cifrado en tránsito y reposo, gestión de claves y protección de plantillas;
- políticas de conservación, eliminación, rectificación y bloqueo;
- auditoría inalterable de consultas, accesos, exportaciones y decisiones;
- evaluación de impacto, pruebas de seguridad y evaluación de precisión y sesgos;
- manejo de incidentes, supervisión humana y procedimiento de impugnación/revisión.

La autoridad institucional de la Policía Nacional debe aplicarse conforme a sus competencias y a la habilitación legal específica. Este documento no declara que exista una autorización general e ilimitada para acceder a cualquier dato, cámara, micrófono o dispositivo.

## 8. Estado y pendientes de implementación

Este archivo registra el requisito y la arquitectura funcional acordada. No acredita que existan actualmente el enrolamiento biométrico completo, los modelos de comparación, el motor de búsqueda, las integraciones de cámaras/audio, la conexión con teléfonos participantes ni los permisos institucionales.

La implementación deberá dividirse en tareas verificables: diseño de datos y amenazas, enrolamiento y consentimiento, almacenamiento protegido, control de acceso y auditoría, conectores autorizados de fuentes, evaluación de modelos, interfaz de revisión humana y pruebas integrales. No cargar datos biométricos reales ni habilitar búsquedas operativas durante desarrollo sin autorización y salvaguardas aprobadas.
