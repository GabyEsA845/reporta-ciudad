# Reporta Ciudad

Aplicación Flutter para reportar problemas urbanos (baches, basura, alumbrado,
señalización) con foto y ubicación, y consultarlos en un mapa comunitario.

**Tablero Trello:** https://trello.com/b/EtHAkxXz/reporta-ciudad-sprint-final-flutter
**Repositorio:** https://github.com/GabyEsA845/reporta-ciudad

## Integrante

Proyecto individual: **Gabriel Marcelo Espinoza Angulo**, a cargo de la
planificación, el desarrollo, las pruebas y la documentación.
Ubicación de referencia: Cercado, Cochabamba, Bolivia.

## Funcionalidades

- [x] Arquitectura MVVM (View / ViewModel / Repository) con Provider
- [x] Navegación con go_router (6 rutas) y acceso protegido por sesión
- [x] Formularios validados con estados de carga
- [x] Autenticación con Firebase Authentication (registro, inicio y cierre de sesión)
- [x] Reportes guardados y consultados en Cloud Firestore (con reglas de seguridad)
- [x] Favoritos en SQLite (sqflite) disponibles sin conexión
- [ ] Mapa OpenStreetMap (flutter_map) con marcadores
- [ ] Foto del reporte subida a Cloudinary

## Tecnologías

Flutter 3.50 · Dart 3.14 · go_router · provider · Firebase Auth · Cloud Firestore ·
sqflite · flutter_map (OSM) · Cloudinary

## Estructura

```
lib/
├── core/        # rutas, tema, constantes
├── data/        # modelos y repositorios (acceso a datos)
└── ui/
    ├── viewmodels/
    └── views/
docs/            # planificación, backlog de Trello y flujo de Git
```

## Configuración (sin secretos)

La app lee la configuración de Firebase en tiempo de compilación con
`--dart-define-from-file`. No se sube `google-services.json` ni ninguna clave:

1. Copia `env.example.json` como `env.json` (está en `.gitignore`).
2. Rellena los valores de tu proyecto Firebase (Configuración del proyecto →
   Tus apps → app Android `com.reportaciudad.reporta_ciudad`):

| Variable | Ejemplo |
|---|---|
| `FIREBASE_API_KEY` | `tu-api-key` |
| `FIREBASE_APP_ID` | `1:000000000000:android:0000000000000000000000` |
| `FIREBASE_MESSAGING_SENDER_ID` | `000000000000` |
| `FIREBASE_PROJECT_ID` | `tu-proyecto` |
| `FIREBASE_STORAGE_BUCKET` | `tu-proyecto.firebasestorage.app` |

3. En Firebase habilita **Authentication → Correo/contraseña** y crea
   **Cloud Firestore**; publica las reglas de [`firestore.rules`](firestore.rules).

Si falta la configuración, la app muestra una pantalla explicando qué hacer en
lugar de cerrarse. En la Tarea 3 se agregarán `CLOUDINARY_CLOUD_NAME` y
`CLOUDINARY_UPLOAD_PRESET`. **No se suben contraseñas, tokens ni el `api_secret`
de Cloudinary al repositorio.**

## Cómo ejecutar

```bash
git clone https://github.com/GabyEsA845/reporta-ciudad.git
cd reporta-ciudad
flutter pub get
flutter run --dart-define-from-file=env.json
```

Pruebas unitarias y de widgets (no necesitan Firebase):

```bash
flutter test
```

## Demo (Tarea 2)

Recorrido probado en el emulador Android: registro → lista de reportes →
nuevo reporte guardado en Firestore → detalle → marcar favorito → el favorito
sigue ahí tras reiniciar la app (SQLite) → cerrar e iniciar sesión.

| Login | Reportes | Detalle | Favoritos |
|---|---|---|---|
| ![](docs/capturas/01_login.png) | ![](docs/capturas/02_reportes.png) | ![](docs/capturas/03_detalle.png) | ![](docs/capturas/04_favoritos.png) |

## Documentación

- [Planificación y MVP](docs/PLANIFICACION.md)
- [Backlog para Trello](docs/TRELLO_BACKLOG.md)
- [Flujo de trabajo con Git](docs/GUIA_GIT.md)
