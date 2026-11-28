# Huellitas Radar (proyecto único)

huellitas_radar/
├── iniciar_huellitas.bat      <- doble clic: prepara y arranca todo
├── scripts/parchar_manifest.ps1
├── lib/                       <- app Flutter
├── pubspec.yaml
├── server/                    <- backend Dart (shelf + postgres)
├── database/huellitas_db.sql
└── android_manifest_permisos.xml (referencia manual)

## Inicio rápido (Windows)
1. Descomprime la carpeta y colócala donde quieras trabajar.
2. Doble clic en iniciar_huellitas.bat. El script:
   - genera la carpeta android (flutter create) si falta, sin tocar tu lib/ ni pubspec.yaml
   - agrega los permisos y usesCleartextTraffic al AndroidManifest
   - ejecuta flutter pub get y dart pub get (server)
   - crea la base huellitas_db y carga los datos de prueba (si psql está en el PATH)
   - abre el servidor API en otra ventana y comprueba /api/salud
   - te muestra tu IP para usar con teléfono físico y ofrece ejecutar flutter run
3. Abre la carpeta en Android Studio (File > Open).
