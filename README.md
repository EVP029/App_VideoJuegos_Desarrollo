# Gameboxd 🎮

App para iOS hecha en SwiftUI, tipo Letterboxd pero para videojuegos: buscas juegos, escribes reseñas, ves lo que opina la comunidad y armas tu perfil de jugador.

## Equipo

- Emilio Velázquez Puente
- Esteban Amezcua Núñez
- Abner Bucio Camarena

Universidad Panamericana, campus Mixcoac. Proyecto final de Desarrollo de Apps.

## Cómo correrla

1. Clona el repositorio y abre `Gameboxd.xcodeproj` en Xcode 16 o más reciente.
2. Elige un simulador de iPhone (iOS 17 o más reciente).
3. Presiona **Run** (⌘R).

## Pantallas

| Pantalla | Qué hace |
|---|---|
| **Buscar** (`BuscadorView`) | Lista de juegos con barra de búsqueda, filtros por género y plataforma, y un menú para ordenar (nombre, año, IGN) y mostrar solo juegos de Steam o aclamados. |
| **Detalle** (`DetalleJuegoView`) | Información del juego, calificaciones de IGN, Steam y Gameboxd, botón para escribir o editar tu reseña, botón de favorito ❤️, reseñas de Gameboxd y reseñas reales de Steam. |
| **Reseñar** (`NuevaResenaView`) | Formulario para calificar (1 a 5 estrellas), estado, horas y opinión. Se usa para escribir la reseña y también para editarla (solo hay una reseña por juego). |
| **Comunidad** (`ComunidadView`) | Todas las reseñas, de la más nueva a la más vieja. |
| **Perfil** (`PerfilView`) | Perfil estilo red social: banner con degradado, foto, bio, estadísticas, juegos favoritos y cuadrícula con las portadas de los juegos reseñados. |
| **Editar perfil** (`EditarPerfilView`) | Cambiar banner, nombre, correo, bio y foto (de la galería con `PhotosPicker` o un ícono). |
| **Mi reseña** (`DetalleResenaView`) | Se abre al tocar una portada del perfil: muestra la reseña completa del usuario, con opción de ver el juego, editarla o borrarla. |

La navegación se hace con `NavigationStack` y `NavigationLink`. Cada pestaña del `TabView` tiene su propio `NavigationStack`.

## Arquitectura (MVVM)

```
Gameboxd/
├── GameboxdApp.swift        // Crea los ViewModels y los comparte con .environmentObject
├── Models/                  // Videojuego, Resena, Usuario, ResenaSteam (struct), EstadoJuego y OrdenJuegos (enum)
├── Services/
│   ├── JuegosService.swift       // Lee los JSON locales y maneja errores
│   ├── SteamService.swift        // Pide reseñas reales a la API de Steam
│   └── AlmacenamientoLocal.swift // Guarda reseñas, favoritos y perfil en UserDefaults
├── ViewModels/              // JuegosViewModel, ResenasViewModel, PerfilViewModel, SteamViewModel (ObservableObject)
├── Views/                   // Pantallas
│   └── Components/          // Componentes reutilizables
└── Resources/               // juegos.json y resenas.json
```

- **Modelos:** `struct` para los datos y `enum` para el estado del juego (completado, jugando, abandonado, pendiente).
- **Estado:** `@State` para los formularios, `@Binding` en `EstrellasSelector`, `FiltroOpciones` y `SelectorFoto`, y `@StateObject` / `@EnvironmentObject` para los ViewModels.
- **Autor de las reseñas:** cada reseña muestra el nombre y la foto de quien la escribió. Las del usuario usan su perfil actual, así que si cambia su nombre o foto, sus reseñas se actualizan solas.
- **Una reseña por juego:** si ya reseñaste un juego, el botón cambia a *Editar mi reseña* y abre el mismo formulario con tus datos.
- **Favoritos:** se marcan con el corazón en la página de cada juego (no hace falta reseñarlo) y se guardan en `UserDefaults` como una lista de `id`.
- **Datos:** el catálogo y las reseñas de la comunidad vienen de JSON local (`juegos.json`, `resenas.json`). Las reseñas del usuario y su perfil (incluida su foto) se guardan con `UserDefaults`.
- **API real (Steam):** `SteamService` consume la API pública de reseñas de Steam (`IUserReviewsService/GetAppReviews`, no necesita clave) y las portadas se descargan del CDN de Steam con `AsyncImage`. Los juegos que no están en Steam (los de Nintendo y Minecraft) muestran "no disponible en Steam" y usan una imagen de RAWG.
- **Calificaciones:** en el detalle de cada juego se muestran la calificación de **IGN** (dato fijo en `juegos.json`, porque IGN no tiene API), el porcentaje de reseñas positivas en **Steam** (API) y el promedio de **Gameboxd**.
- **Imágenes de RAWG:** los juegos de Nintendo y Minecraft no están en Steam, así que su imagen viene de [RAWG](https://rawg.io), con un link a su página como piden sus condiciones.
- **Carga y errores:** cada pantalla que lee datos muestra `VistaCargando` mientras carga y `VistaError` con un botón de *Reintentar* si algo falla (por ejemplo, sin internet al pedir reseñas de Steam).

## Componentes reutilizables

`PortadaJuego`, `EstrellasView`, `EstrellasSelector`, `FilaJuego`, `TarjetaResena`, `TarjetaResenaSteam`, `TarjetaCalificacion`, `FotoPerfil`, `BannerPerfil`, `CeldaResena`, `FiltroOpciones`, `SelectorFoto`, `TarjetaEstadistica`, `VistaCargando`, `VistaError`.
