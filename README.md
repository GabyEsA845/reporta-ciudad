# Reporta Ciudad

Aplicación Flutter para reportar problemas urbanos (baches, basura, alumbrado,
señalización) con foto y ubicación, y consultarlos en un mapa comunitario.
Pensada para Cercado, Cochabamba (Bolivia).

**Tablero Trello:** https://trello.com/b/EtHAkxXz/reporta-ciudad-sprint-final-flutter
**Repositorio:** https://github.com/GabyEsA845/reporta-ciudad

## Integrante

Proyecto individual: **Gabriel Marcelo Espinoza Angulo**, a cargo de la
planificación, el desarrollo, las pruebas y la documentación.

## Funcionalidades (MVP terminado)

- [x] Arquitectura MVVM (View / ViewModel / Repository) con Provider
- [x] Navegación con go_router y acceso protegido por sesión
- [x] Autenticación con Firebase Authentication (registro, inicio y cierre de sesión)
- [x] Reportes guardados y consultados en Cloud Firestore, con reglas de seguridad
- [x] Mapa OpenStreetMap (flutter_map) con un marcador por reporte, coloreado por categoría, y atribución visible
- [x] Ubicación del reporte con GPS (geolocator) o tocando el mapa
- [x] Foto del reporte (cámara o galería) subida a Cloudinary con un *upload preset* sin firma
- [x] Favoritos en SQLite (sqflite) disponibles sin conexión
- [x] Modo sin conexión: el reporte creado sin red queda en cola y se publica solo al volver la conexión
- [x] Validaciones de formulario, estados de carga y mensajes de error con opción de reintentar

## Capturas

| Login | Reportes | Mapa | Marcador |
|---|---|---|---|
| ![](docs/capturas/01_login.png) | ![](docs/capturas/02_lista.png) | ![](docs/capturas/03_mapa.png) | ![](docs/capturas/04_marcador.png) |

| Nuevo reporte | Detalle | Sin conexión | Favoritos |
|---|---|---|---|
| ![](docs/capturas/05_formulario.png) | ![](docs/capturas/06_detalle.png) | ![](docs/capturas/07_sin_conexion.png) | ![](docs/capturas/08_favoritos.png) |

## Tecnologías

Flutter 3.50 · Dart 3.14 · provider · go_router · firebase_auth · cloud_firestore ·
sqflite · flutter_map + latlong2 (OpenStreetMap) · geolocator · image_picker · http (Cloudinary)

## Arquitectura

```
lib/
├── core/            # configuración (env), rutas, tema, constantes
├── data/
│   ├── models/      # Reporte, Favorito
│   ├── repositories/# Auth, Reporte (Firestore), Favorito (SQLite), Imagen (Cloudinary)
│   └── services/    # base de datos local, servicio de ubicación GPS
└── ui/
    ├── viewmodels/  # AuthViewModel, ReportesViewModel, FavoritosViewModel
    ├── views/       # login, inicio, mapa, nuevo reporte, detalle, favoritos
    └── widgets/     # MapaOsm, SelectorUbicacion, ImagenReporte, estilos por categoría
```

Las vistas solo observan a los ViewModels (`ChangeNotifier`); los ViewModels
usan repositorios abstractos, por eso las pruebas los reemplazan por versiones
falsas sin necesitar Firebase, Cloudinary ni GPS.

## Modelo de datos

**Cloud Firestore**, colección `reportes`:

| Campo | Tipo | Descripción |
|---|---|---|
| `titulo` | string | 5 a 60 caracteres |
| `descripcion` | string | 10 a 500 caracteres |
| `categoria` | string | bache, basura, alumbrado, senalizacion, otro |
| `latitud`, `longitud` | double | ubicación del problema |
| `imagenUrl` | string / null | URL segura de Cloudinary |
| `usuarioId` | string | uid de Firebase Auth del autor |
| `fecha` | timestamp | fecha de creación |

Reglas ([`firestore.rules`](firestore.rules)): leer requiere sesión; crear exige
que `usuarioId` sea el usuario autenticado y que título y coordenadas sean
válidos; editar y borrar solo el autor.

**SQLite local**, tabla `favoritos`: `id`, `usuario_id`, `titulo`, `categoria`,
`latitud`, `longitud`, `imagen_url`, `guardado_en` (clave primaria `id + usuario_id`).

## Configuración (sin secretos)

La app lee su configuración en tiempo de compilación con
`--dart-define-from-file`. No se sube `google-services.json`, ninguna clave
privada ni el `api_secret` de Cloudinary:

1. Copia `env.example.json` como `env.json` (está en `.gitignore`).
2. Rellena tus valores:

| Variable | Ejemplo | Dónde se obtiene |
|---|---|---|
| `FIREBASE_API_KEY` | `tu-api-key` | Firebase → Configuración del proyecto → app Android |
| `FIREBASE_APP_ID` | `1:000000000000:android:0000000000000000000000` | ídem |
| `FIREBASE_MESSAGING_SENDER_ID` | `000000000000` | ídem |
| `FIREBASE_PROJECT_ID` | `tu-proyecto` | ídem |
| `FIREBASE_STORAGE_BUCKET` | `tu-proyecto.firebasestorage.app` | ídem |
| `CLOUDINARY_CLOUD_NAME` | `tu-cloud-name` | Cloudinary → Dashboard |
| `CLOUDINARY_UPLOAD_PRESET` | `tu-preset-sin-firma` | Cloudinary → Settings → Upload → preset en modo *Unsigned* |

3. En Firebase habilita **Authentication → Correo/contraseña**, crea
   **Cloud Firestore** y publica las reglas de [`firestore.rules`](firestore.rules).
4. En Cloudinary crea un *upload preset* **sin firma** (recomendado: carpeta
   `reporta_ciudad`, solo imágenes). La subida usa únicamente el nombre de la
   nube y el preset, que no son secretos.

Si falta la configuración de Firebase, la app muestra una pantalla explicando
qué hacer. Si falta la de Cloudinary, el formulario avisa que las fotos no están
disponibles y el resto funciona igual.

## Cómo ejecutar

```bash
git clone https://github.com/GabyEsA845/reporta-ciudad.git
cd reporta-ciudad
flutter pub get
flutter run --dart-define-from-file=env.json
```

Permisos Android usados: internet y ubicación (precisa y aproximada).

## Pruebas

```bash
flutter test
```

14 pruebas unitarias y de widgets, sin servicios externos:

- `auth_viewmodel_test.dart`: inicio de sesión, errores y cierre de sesión.
- `reportes_viewmodel_test.dart`: crear con ubicación, subir foto, fallo de subida (no se guarda), modo sin conexión, error del repositorio y miniaturas de Cloudinary.
- `favoritos_viewmodel_test.dart`: marcar y desmarcar, favoritos separados por usuario y quitar sin conexión.
- `nuevo_reporte_view_test.dart`: el formulario muestra los errores de validación y el botón de GPS completa la ubicación.
- `widget_test.dart`: el modelo `Reporte` se serializa y deserializa sin perder datos.

Además se probó el flujo completo en un emulador Android 17 (API 37):
registro e inicio de sesión, mapa, reporte con foto de galería y GPS, detalle,
favoritos, creación sin conexión y sincronización al volver la red.

## Atribuciones

- Mapas © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright), mostrados con flutter_map.
- Fotos de demostración tomadas de Wikimedia Commons:
  - "A pothole in Dilova Street in Kyiv" de Роман Рябенко, CC0.
  - "Garbage pile - panoramio" de dans362, CC BY 3.0.
  - "Street light 07092012" de Joydeep, CC BY-SA 3.0.

## Documentación

- [Planificación y MVP](docs/PLANIFICACION.md)
- [Backlog para Trello](docs/TRELLO_BACKLOG.md)
- [Flujo de trabajo con Git](docs/GUIA_GIT.md)
- [Pruebas funcionales](docs/PRUEBAS.md)
