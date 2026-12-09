# Pruebas funcionales · Reporta Ciudad

Probadas el 08/12/2026 en un emulador Android 17 (API 37) con Firebase y
Cloudinary reales. Además, `flutter test` ejecuta 14 pruebas automáticas.

| # | Prueba | Entrada | Resultado esperado | Resultado obtenido |
|---|---|---|---|---|
| 1 | Crear un reporte completo | Foto de galería, título "Luminaria apagada en Av. Ayacucho", categoría Alumbrado, descripción y botón "Usar mi ubicación" | La foto se sube a Cloudinary, el reporte se guarda en Firestore y aparece en la lista y en el mapa con su marcador | Correcto: mensaje "Reporte publicado.", miniatura en la lista, marcador amarillo en el mapa y coordenadas -17.39200, -66.15920 en el detalle |
| 2 | Validar el formulario | Tocar "Publicar reporte" con el formulario vacío | No se guarda nada y cada campo obligatorio muestra su mensaje | Correcto: aparecen los errores de título, descripción y "Marca la ubicación del problema."; Firestore no recibe datos (también cubierto por `nuevo_reporte_view_test.dart`) |
| 3 | Crear sin conexión y sincronizar | Modo avión activado, reporte "Semaforo apagado en la Recoleta" con GPS; luego se desactiva el modo avión | La app no se cierra, avisa que el reporte quedó en el teléfono y lo publica sola al volver la red; los favoritos siguen disponibles sin red | Correcto: aviso "Sin conexión: el reporte se guardó en el teléfono...", favoritos visibles offline y el reporte aparece en la lista y el mapa (6 reportes) tras reconectar |
