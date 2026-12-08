# Tarea 1 · Planificación y estructura inicial

## 1. Tema del proyecto

**Reporta Ciudad**: app móvil para que los ciudadanos reporten problemas urbanos
(baches, basura acumulada, luminarias apagadas, señalización dañada) con **foto**
y **ubicación**, y los consulten en un **mapa** comunitario.

**Problema:** los vecinos ven los problemas de su barrio, pero no tienen una
forma simple de registrarlos con evidencia ni de ver qué ya fue reportado.

**Objetivo del sprint:** entregar en 7 días un MVP funcional que cubra el
recorrido completo del usuario descrito abajo.

## 2. Definición del MVP

### Recorrido principal del usuario

```
Iniciar sesión → Crear reporte (título, categoría, descripción, foto, ubicación)
→ Guardar en la nube → Ver reportes en lista y en el mapa
→ Abrir detalle → Marcar como favorito (guardado local) → Cerrar sesión
```

### Funciones mínimas (dentro del MVP)

| # | Función | Requisito del curso que cubre |
|---|---------|-------------------------------|
| F1 | Registro, inicio y cierre de sesión | Firebase Authentication |
| F2 | Solo usuarios autenticados acceden a la app | Acceso protegido (redirect go_router) |
| F3 | Crear reporte con formulario validado | Validaciones, async/await, estados de carga |
| F4 | Subir foto del problema | Cloudinary (upload preset *unsigned*) |
| F5 | Guardar y listar reportes de todos los usuarios | Cloud Firestore |
| F6 | Ver reportes como marcadores en el mapa | flutter_map + OpenStreetMap con atribución |
| F7 | Marcar/desmarcar favoritos y verlos sin conexión | SQLite (sqflite) |
| F8 | Navegación entre pantallas | go_router (6 rutas) |

### Fuera del alcance (si sobra tiempo)
Cambiar el estado del reporte (pendiente/resuelto), filtros por categoría,
comentarios y notificaciones.

## 3. Pantallas y rutas (go_router)

| Ruta | Pantalla | Protegida |
|------|----------|-----------|
| `/login` | LoginView: inicio de sesión y registro | No |
| `/` | HomeView: lista de reportes | Sí |
| `/reportes/nuevo` | NuevoReporteView: formulario, foto y ubicación | Sí |
| `/reportes/:id` | DetalleReporteView: detalle y botón de favorito | Sí |
| `/mapa` | MapaView: mapa OSM con marcadores | Sí |
| `/favoritos` | FavoritosView: favoritos desde SQLite | Sí |

## 4. Arquitectura MVVM

```
lib/
├── main.dart                 # Inyección de dependencias (Provider)
├── app.dart                  # MaterialApp.router
├── core/
│   ├── constants/            # Constantes y categorías
│   ├── router/               # go_router + protección de rutas
│   └── theme/
├── data/                     # MODEL + REPOSITORY
│   ├── models/               # Reporte
│   ├── repositories/         # Contratos e implementaciones (Auth, Reportes, Favoritos)
│   └── services/             # Firebase, SQLite, Cloudinary (Tarea 2)
└── ui/
    ├── viewmodels/           # VIEWMODEL (ChangeNotifier)
    └── views/                # VIEW (widgets)
```

- **View:** solo dibuja la interfaz y llama al ViewModel. No conoce Firebase ni SQLite.
- **ViewModel:** maneja el estado (cargando, error, datos) y la lógica de la pantalla.
- **Repository:** interfaz abstracta. Así cambiamos la implementación (memoria →
  Firebase) sin modificar las vistas. Es una decisión técnica para la defensa.

## 5. Esquema de datos

### Cloud Firestore: colección `reportes`
| Campo | Tipo | Ejemplo |
|-------|------|---------|
| id (doc id) | string | `aB3x...` |
| titulo | string | "Bache profundo en la avenida" |
| descripcion | string | "Bache de 1 m en el carril derecho" |
| categoria | string | `bache` \| `basura` \| `alumbrado` \| `senalizacion` \| `otro` |
| latitud / longitud | number | -17.3935 / -66.1570 (Cercado, Cochabamba) |
| imagenUrl | string | `https://res.cloudinary.com/...` |
| usuarioId | string | uid de Firebase Auth |
| fecha | timestamp | 2026-12-08 |

### SQLite local: tabla `favoritos`
```sql
CREATE TABLE favoritos (
  id TEXT NOT NULL,         -- mismo id del reporte en Firestore
  usuario_id TEXT NOT NULL, -- favoritos por usuario
  titulo TEXT NOT NULL,
  categoria TEXT NOT NULL,
  latitud REAL NOT NULL,
  longitud REAL NOT NULL,
  imagen_url TEXT,
  guardado_en TEXT NOT NULL,
  PRIMARY KEY (id, usuario_id)
);
```
**Propósito:** el usuario consulta sus reportes favoritos aunque no tenga conexión.

### Cloudinary
Carpeta `reporta_ciudad/` con un upload preset **unsigned**. En la app solo van
`cloud_name` y el nombre del preset, nunca el `api_secret`.

## 6. Integrante y roles

Proyecto **individual** (la modalidad permite equipos de 1 a 4 integrantes).

| Integrante | Roles asumidos | Componentes a cargo |
|------------|----------------|---------------------|
| Gabriel Marcelo Espinoza Angulo | Planificación, desarrollo, pruebas y documentación | Todos: MVVM y go_router, Firebase Auth, Firestore, SQLite, mapa OSM, Cloudinary, validaciones, README e informe |

Aunque el trabajo es de una sola persona, se organiza por **componentes**, con una
tarjeta de Trello, una rama y un Pull Request por cada uno. Así queda evidencia
verificable del avance día a día.

## 7. Cronograma del sprint (8 al 14 de diciembre de 2026)

| Día | Fecha | Meta |
|-----|-------|------|
| 1 | Mar 08/12 | MVP, Trello, GitHub, proyecto Flutter y primer commit |
| 2 | Mié 09/12 | MVVM y navegación integradas (PR a `main`) |
| 3 | Jue 10/12 | Firebase Auth, Firestore y SQLite operativos |
| 4 | Vie 11/12 | Mapa OSM y carga de imagen a Cloudinary |
| 5 | Sáb 12/12 | Validaciones, errores, estados de carga e integración |
| 6 | Dom 13/12 | Pruebas, correcciones, README, informe y video |
| 7 | Lun 14/12 | Presentación y defensa |

## 8. Flujo de trabajo con Git

- `main`: siempre compila. Los cambios entran por **Pull Request** desde una rama.
- Ramas por tarea: `feature/<componente>` (ej. `feature/auth-firebase`, `feature/mapa-osm`).
- Cada PR se enlaza en su tarjeta de Trello y se fusiona después de verificar que la app compila.
- Mensajes de commit: `feat: ...`, `fix: ...`, `docs: ...`, `refactor: ...`.
