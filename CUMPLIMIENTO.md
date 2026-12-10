# Cumplimiento de instrucciones e historias de usuario

Este documento explica cómo la aplicación **Fútbol Hoy** cumple cada punto de
`instrucciones.md` y cada criterio de aceptación de `HU.md`. Para cada punto se
indica qué se hizo y en qué archivo está, para que se pueda verificar en el código.

Estado de verificación:

- `flutter analyze`: sin problemas.
- `flutter test`: 8 de 8 pruebas pasan ([test/widget_test.dart](test/widget_test.dart)).
- `flutter build apk --release`: compila correctamente.

---

## 1. Instrucciones de desarrollo

### 1.1 Reglas generales

| Instrucción | Cómo se cumple | Dónde |
|---|---|---|
| Consultar ante contradicciones o ambigüedades | No se encontraron contradicciones entre los documentos. Las decisiones que dependían de una interpretación se informaron al usuario al entregar el código y se documentan en la sección 4 de este archivo. | Sección 4 |
| Ícono personalizado del APK | Un script en Dart dibuja un ícono propio (balón sobre césped con borde negro y sombra dura, en estilo neobrutalista). Luego `flutter_launcher_icons` lo aplica a Android, incluido el ícono adaptativo (API 26+). Reemplaza al ícono por defecto de Flutter. | [tool/generate_icon.dart](tool/generate_icon.dart), [assets/icon/](assets/icon/), configuración en [pubspec.yaml](pubspec.yaml) |
| API key sin escribir en el código | La clave se lee con `String.fromEnvironment('FOOTBALL_API_KEY')` y se inyecta al compilar con `--dart-define-from-file=env.json`. El archivo `env.json` está en `.gitignore`; solo se versiona una plantilla sin clave real. Si falta la key, la app no hace la petición y muestra el error `API_KEY_FALTANTE`. | [lib/core/config/env.dart](lib/core/config/env.dart), [.gitignore](.gitignore), [env.example.json](env.example.json), [lib/core/network/dio_client.dart](lib/core/network/dio_client.dart) |

### 1.2 Stack tecnológico obligatorio

| Requisito | Cómo se cumple | Dónde |
|---|---|---|
| Flutter | Proyecto Flutter (SDK 3.50, Dart 3.14). | [pubspec.yaml](pubspec.yaml) |
| Cliente HTTP `Dio` | Todas las peticiones REST pasan por una instancia de `Dio` con URL base, timeouts y un interceptor. | [lib/core/network/dio_client.dart](lib/core/network/dio_client.dart) |
| API pública de fútbol (football-data.org) | Se usa la API v4 de football-data.org. | [lib/core/config/env.dart](lib/core/config/env.dart) |
| ↳ Consulta de partidos por fecha | `GET /matches?dateFrom=…&dateTo=…` | [matches_remote_data_source.dart:22](lib/features/matches/data/datasources/matches_remote_data_source.dart#L22) |
| ↳ Detalle de un partido por `id` | `GET /matches/{id}` | [matches_remote_data_source.dart:44](lib/features/matches/data/datasources/matches_remote_data_source.dart#L44) |
| ↳ API key en los headers HTTP | Se envía en el header `X-Auth-Token`, como exige football-data.org. | [dio_client.dart:17](lib/core/network/dio_client.dart#L17) |
| Navegación con `Navigator.push` | Al tocar una tarjeta se abre el detalle con `Navigator.push`. | [home_page.dart:85](lib/features/matches/presentation/pages/home_page.dart#L85) |
| Estados asíncronos con `FutureBuilder` | La lista del Home y la pantalla de detalle usan `FutureBuilder` para los estados de carga, error, vacío y datos. | [home_page.dart:117](lib/features/matches/presentation/pages/home_page.dart#L117), [match_detail_page.dart:69](lib/features/matches/presentation/pages/match_detail_page.dart#L69) |

### 1.3 Arquitectura: Clean Architecture con vertical slicing

El código se agrupa **por feature** (`features/matches`) y, dentro de esa
feature, se separa en las tres capas pedidas. Lo que comparten varias features
va en `core/`.

```
lib/
├── main.dart                         # Composición de dependencias
├── app.dart                          # MaterialApp, tema, idioma español
├── core/                             # Código compartido
│   ├── config/      env.dart         # API key por --dart-define
│   ├── errors/      app_exception.dart
│   ├── network/     dio_client.dart  # Dio + traducción de errores HTTP
│   ├── theme/       neo_theme.dart   # Diseño neobrutalista
│   ├── utils/       app_logger.dart  # Registro en consola
│   └── widgets/                      # NeoCard, NeoButton, carga/vacío/error
└── features/matches/
    ├── domain/                       # DOMINIO: no depende de Flutter ni de Dio
    │   ├── entities/football_match.dart
    │   ├── repositories/matches_repository.dart   (contrato abstracto)
    │   └── usecases/get_matches_by_date.dart, get_match_detail.dart
    ├── data/                         # DATOS: implementa el contrato del dominio
    │   ├── datasources/matches_remote_data_source.dart  (Dio)
    │   ├── models/match_model.dart                       (JSON → entidad)
    │   └── repositories/matches_repository_impl.dart
    └── presentation/                 # PRESENTACIÓN: solo usa casos de uso
        ├── pages/home_page.dart, match_detail_page.dart
        ├── widgets/  match_card, league_header, date_selector_card, team_badge
        └── utils/match_formatters.dart
```

Por qué esta estructura cumple Clean Architecture:

- **Las dependencias van hacia el dominio.** El dominio solo define entidades,
  el contrato `MatchesRepository` y los casos de uso, sin importar Flutter, Dio
  ni JSON.
- **Datos implementa el dominio.** `MatchesRepositoryImpl` implementa el
  contrato, usa el datasource remoto y convierte los errores técnicos en
  `AppException`.
- **Presentación no conoce la API.** Las páginas reciben los casos de uso
  `GetMatchesByDate` y `GetMatchDetail` y nunca llaman a Dio directamente.
- **Las dependencias se arman en un solo lugar**, en
  [lib/main.dart](lib/main.dart): datasource → repositorio → casos de uso → UI.
  Gracias a eso, las pruebas sustituyen el repositorio por uno falso sin tocar
  la UI.

---

## 2. Historias de usuario

### H01 — Ver partidos del día actual

| Criterio | Cómo se cumple | Dónde |
|---|---|---|
| **Carga inicial** | En `initState` del Home se toma la fecha actual del dispositivo y se crea el `Future` de la consulta, que el `FutureBuilder` resuelve al mostrar la pantalla. | [home_page.dart:49-54](lib/features/matches/presentation/pages/home_page.dart#L49-L54) |
| **Agrupación por liga** | Los partidos, ordenados por hora, se agrupan por `competition.id`. Cada grupo tiene una cabecera con el nombre de la liga, el país y el número de partidos. | [home_page.dart:184](lib/features/matches/presentation/pages/home_page.dart#L184), [league_header.dart](lib/features/matches/presentation/widgets/league_header.dart) |
| ↳ Equipo local y visitante | Cada tarjeta muestra los dos equipos con su nombre y abreviatura. | [match_card.dart](lib/features/matches/presentation/widgets/match_card.dart) |
| ↳ Marcador o `"vs"` | `hasScore` es verdadero solo si el partido ya empezó y tiene goles registrados. En ese caso se muestra `2 - 1`; si no, `vs`. | [football_match.dart:92](lib/features/matches/domain/entities/football_match.dart#L92), [match_formatters.dart:33](lib/features/matches/presentation/utils/match_formatters.dart#L33) |
| ↳ Hora de inicio en hora local | La API entrega la hora en UTC y se convierte con `toLocal()` a la zona horaria del dispositivo (en Ecuador, UTC-5). | [football_match.dart:89](lib/features/matches/domain/entities/football_match.dart#L89) |
| **Sin partidos** | Si la lista llega vacía, se muestra centrado el texto exacto `"No hay partidos programados en esta fecha"`, definido como constante. | [home_page.dart:16](lib/features/matches/presentation/pages/home_page.dart#L16), [home_page.dart:131](lib/features/matches/presentation/pages/home_page.dart#L131) |
| **Errores: mensaje + detalle técnico** | Cada `DioException` se traduce a un `AppException` con un mensaje comprensible. Se distinguen error de red, *timeout*, *rate limit* (429), no autorizado (401/403), no encontrado (404), petición inválida (400), error de servidor (5xx) y respuesta inválida (JSON con formato inesperado). La pantalla de error muestra el mensaje, el **tipo de error**, el **código HTTP** (o `N/A`) y un botón para reintentar. | [dio_client.dart](lib/core/network/dio_client.dart), [neo_states.dart:166-170](lib/core/widgets/neo_states.dart#L166-L170) |
| **Errores: registro en consola** | El repositorio registra cada fallo con `AppLogger.error`, usando `debugPrint` y `dart:developer`. Incluye el tipo, el código HTTP, la URL y la traza de la pila. | [matches_repository_impl.dart:59-85](lib/features/matches/data/repositories/matches_repository_impl.dart#L59-L85), [app_logger.dart](lib/core/utils/app_logger.dart) |

**Detalle sobre la fecha local.** La API filtra las fechas en UTC. Un partido
que en Ecuador empieza a las 20:00 del día 10 corresponde en UTC a la 01:00
del día 11. Para no perderlo, el repositorio consulta una ventana UTC un poco
más amplia y luego se queda solo con los partidos cuya hora local cae en el
día elegido
([matches_repository_impl.dart:18-41](lib/features/matches/data/repositories/matches_repository_impl.dart#L18-L41)).

### H02 — Filtrar partidos por fecha

| Criterio | Cómo se cumple | Dónde |
|---|---|---|
| **E1 — Fecha con partidos** | Al tocar la tarjeta de fecha se abre `showDatePicker`. Al confirmar, `_load` guarda la nueva fecha y crea un nuevo `Future`, es decir, una nueva consulta a la API. El `FutureBuilder` muestra el resultado. | [home_page.dart:56-81](lib/features/matches/presentation/pages/home_page.dart#L56-L81) |
| **E2 — Fecha sin partidos** | La nueva consulta pasa por el mismo `FutureBuilder`; si no hay resultados, aparece el mensaje exacto. | [home_page.dart:131](lib/features/matches/presentation/pages/home_page.dart#L131) |
| **E3 — Rango ±30 días** | `firstDate` es hoy − 30 días y `lastDate` es hoy + 30 días, calculados con la fecha del dispositivo cada vez que se abre el selector. `initialDate` es la fecha de hoy, así que siempre es seleccionable y aparece preseleccionada. El propio `DatePicker` deshabilita las fechas fuera del rango. Se usa el modo solo calendario para que no se pueda escribir una fecha fuera de rango. | [home_page.dart:65-76](lib/features/matches/presentation/pages/home_page.dart#L65-L76) |
| **E4 — Cancelación** | Si el usuario cancela o cierra el selector, `showDatePicker` devuelve `null` y el método termina sin `setState`: la fecha y la lista se mantienen y no se vuelve a consultar la API. | [home_page.dart:79](lib/features/matches/presentation/pages/home_page.dart#L79) |

### H03 — Ver detalle de un partido

| Criterio | Cómo se cumple | Dónde |
|---|---|---|
| **E1 — Navegación y consulta** | Al tocar la tarjeta se ejecuta `Navigator.push` hacia `MatchDetailPage` con el `id` del partido. La página llama a `GetMatchDetail(id)`, que consulta `GET /matches/{id}`. | [home_page.dart:85](lib/features/matches/presentation/pages/home_page.dart#L85), [match_detail_page.dart:32-35](lib/features/matches/presentation/pages/match_detail_page.dart#L32-L35) |
| **E2 — Visualización completa** | El marcador grande muestra los equipos local y visitante y el marcador o `vs`. Debajo hay una tabla con la liga, el país, la jornada, el estadio, la fecha completa y la hora local con su desfase UTC. | [match_detail_page.dart:88-130](lib/features/matches/presentation/pages/match_detail_page.dart#L88-L130) |
| **E3 — Regreso al Home** | El Home sigue en la pila de navegación y conserva su `State` (fecha y `Future` ya resuelto). Al volver con el botón del sistema o con el botón del `AppBar` (`Navigator.maybePop`), la pantalla se reconstruye con los mismos datos y no hace otra consulta. | [match_detail_page.dart:60](lib/features/matches/presentation/pages/match_detail_page.dart#L60) |
| **E4 — Sin jornada** | Las filas se arman como una lista con `if`. Si `matchday` es `null` (por ejemplo, en eliminatorias de copa), la fila **no se agrega**, así que no queda ningún espacio vacío. Lo mismo ocurre con el estadio si no está disponible. El modelo acepta `matchday: null` sin lanzar errores. | [match_detail_page.dart:100-102](lib/features/matches/presentation/pages/match_detail_page.dart#L100-L102), [match_model.dart](lib/features/matches/data/models/match_model.dart) |

---

## 3. Diseño neobrutalista con temática de fútbol

| Rasgo neobrutalista | Aplicación | Dónde |
|---|---|---|
| Bordes negros gruesos | Borde de 3 px en tarjetas, botones, cabeceras y escudos. | [neo_theme.dart](lib/core/theme/neo_theme.dart) |
| Sombras duras sin difuminado | `BoxShadow` desplazada y sin *blur*. Al presionar una tarjeta, esta se mueve sobre su sombra. | [neo_card.dart](lib/core/widgets/neo_card.dart) |
| Colores saturados y planos | Verde césped, amarillo tarjeta amarilla y rojo tarjeta roja sobre un fondo crema con retícula de puntos. | [neo_theme.dart](lib/core/theme/neo_theme.dart), [dot_grid_background.dart](lib/core/widgets/dot_grid_background.dart) |
| Tipografía pesada | Archivo Black para titulares y Space Grotesk para el texto, incluidas en la app. | [assets/fonts/](assets/fonts/) |
| Etiquetas tipo *sticker* | Etiquetas ligeramente inclinadas para "HOY", el estado del partido y el número de partidos. | [neo_card.dart](lib/core/widgets/neo_card.dart) |
| Temática de fútbol | Hoja de calendario con el mes en rojo, carga con un balón que gira y error titulado "¡FUERA DE JUEGO!". El `DatePicker` usa el mismo estilo. | [neo_states.dart](lib/core/widgets/neo_states.dart), [date_selector_card.dart](lib/features/matches/presentation/widgets/date_selector_card.dart) |

---

## 4. Decisiones de interpretación

1. **Hora local.** La HU H01 dice "hora local de Ecuador (y/o hora local del
   dispositivo)". Se usa la zona horaria del dispositivo: en un teléfono en
   Ecuador coincide con la hora de Ecuador (UTC-5) y en otros países también
   es correcta. El detalle muestra el desfase, por ejemplo `UTC-05:00`.
2. **Fecha preseleccionada en el `DatePicker`.** H02 E3 dice que "la fecha
   actual siempre (…) aparece preseleccionada". Se interpretó como la fecha de
   hoy del dispositivo, así que el selector abre siempre en hoy, aunque en
   pantalla se esté viendo otro día.
3. **Escudos.** En la lista se muestra la abreviatura de tres letras del equipo
   en lugar del escudo, porque muchos escudos de la API están en SVG y Flutter
   no los muestra sin un paquete adicional. En el detalle se intenta cargar el
   escudo y, si no se puede, se usa la abreviatura.

---

## 5. Pruebas automatizadas

El archivo [test/widget_test.dart](test/widget_test.dart) usa un repositorio
falso y un reloj fijo para comprobar los criterios sin depender de la red:

| Prueba | Criterio verificado |
|---|---|
| Muestra los partidos de hoy agrupados por liga | H01: carga inicial, agrupación, marcador y `vs` |
| Sin partidos muestra el mensaje exacto | H01 / H02 E2 |
| Error muestra mensaje, tipo y código HTTP | H01: manejo de errores |
| Cancelar el DatePicker conserva la fecha y la lista | H02 E4 |
| Elegir otra fecha consulta de nuevo la API | H02 E1 |
| El detalle sin jornada la omite y al volver se conserva el Home | H03 E1, E3 y E4 |
| Detalle con jornada y estadio | H03 E2 |
| `MatchModel.fromJson` interpreta la respuesta v4 | Capa de datos: jornada nula, equipo sin definir |

Para ejecutarlas: `flutter test`.

> **Limitación:** las pruebas no consultan la API real. La integración con
> football-data.org debe verificarse ejecutando la app con una API key válida
> (ver [README.md](README.md)).
