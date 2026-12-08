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
- [ ] Autenticación con Firebase Authentication
- [ ] Reportes guardados en Cloud Firestore
- [ ] Favoritos en SQLite (sqflite) disponibles sin conexión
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

## Cómo ejecutar

```bash
git clone <url-del-repo>
cd reporta_ciudad
flutter pub get
flutter run
```

> Por ahora el inicio de sesión es simulado: acepta cualquier correo válido y una
> contraseña de al menos 6 caracteres. En la Tarea 2 se conecta a Firebase.

## Configuración (sin secretos)

En las próximas tareas se documentarán aquí las variables necesarias (Firebase,
`CLOUDINARY_CLOUD_NAME` y `CLOUDINARY_UPLOAD_PRESET`) con valores de ejemplo.
**No se suben contraseñas, tokens ni el `api_secret` de Cloudinary al repositorio.**

## Documentación

- [Planificación y MVP](docs/PLANIFICACION.md)
- [Backlog para Trello](docs/TRELLO_BACKLOG.md)
- [Flujo de trabajo con Git](docs/GUIA_GIT.md)
