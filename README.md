# Fútbol Hoy ⚽

App Flutter con diseño neobrutalista que muestra los partidos de fútbol del día
(football-data.org v4), permite elegir otra fecha (±30 días) y ver el detalle de
cada partido.

## Configurar la API key (no se versiona)

1. Regístrate gratis en <https://www.football-data.org/client/register> y copia tu token.
2. Copia `env.example.json` como `env.json` (ya está en `.gitignore`) y pon tu token:

   ```json
   { "FOOTBALL_API_KEY": "tu-token" }
   ```

3. Ejecuta o compila pasando el archivo:

   ```bash
   flutter run --dart-define-from-file=env.json
   flutter build apk --release --dart-define-from-file=env.json
   ```

Si falta la key, la app muestra el error `API_KEY_FALTANTE` y lo registra en consola.

> La API no permite CORS, así que la versión web no funciona. Usa Android.

## Arquitectura (Clean Architecture + vertical slicing)

```
lib/
├── main.dart                 # Composición de dependencias
├── app.dart                  # MaterialApp, tema y localización (es)
├── core/                     # Compartido entre features
│   ├── config/env.dart       # API key vía --dart-define
│   ├── errors/               # AppException + tipos de error
│   ├── network/              # Dio + mapeo de errores HTTP
│   ├── theme/                # Tokens neobrutalistas
│   ├── utils/                # Logger
│   └── widgets/              # NeoCard, NeoButton, estados de carga/vacío/error
└── features/matches/
    ├── data/                 # Datasource remoto (Dio), modelos, repositorio
    ├── domain/               # Entidades, contrato del repositorio, casos de uso
    └── presentation/         # Páginas (Home, Detalle) y widgets
```

- Estados asíncronos con `FutureBuilder`; navegación con `Navigator.push`.
- Las horas se muestran en la zona horaria del dispositivo (en Ecuador, UTC-5).
  La consulta pide una ventana UTC más amplia y filtra por el día local, para no
  perder los partidos nocturnos que en UTC caen al día siguiente.

## Ícono del APK

```bash
dart run tool/generate_icon.dart     # dibuja assets/icon/*.png
dart run flutter_launcher_icons      # aplica el ícono a Android
```

## Pruebas

```bash
flutter test
```
