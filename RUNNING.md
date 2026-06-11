# Senda — Cómo correr la app

## Android (Windows / Mac / Linux) ✅

Ya tenés el SDK y un emulador configurado.

```powershell
# 1. Ver dispositivos/emuladores
flutter emulators

# 2. Lanzar el emulador (o conectá un teléfono con depuración USB)
flutter emulators --launch Medium_Phone_API_35

# 3. Correr la app
cd senda
flutter run -d emulator-5554        # o el id que muestre `flutter devices`

# Atajos en caliente mientras corre:
#   r = hot reload   R = hot restart   q = salir
```

### Generar el APK / App Bundle para distribuir
```powershell
flutter build apk --release            # APK (pruebas / instalación directa)
flutter build appbundle --release      # .aab para subir a Google Play
```

---

## iOS (iPhone / iPad) — requiere macOS ⚠️

**No se puede compilar iOS desde Windows.** Apple exige macOS + Xcode para construir y firmar apps iOS. El código de Senda ya es 100% multiplataforma; solo falta el entorno de build. Tres caminos:

### Opción A — Una Mac (lo más simple)
En cualquier Mac con Xcode instalado:
```bash
cd senda
flutter run -d <iphone-o-simulador>     # simulador o dispositivo físico
flutter build ios --release             # build para firmar/distribuir
open ios/Runner.xcworkspace             # abrir en Xcode para firmar y subir a TestFlight/App Store
```
Necesitás una cuenta **Apple Developer** ($99/año) para correr en un iPhone físico y publicar.

### Opción B — CI en la nube con macOS (sin comprar Mac)
Construir y firmar iOS en un runner macOS administrado:
- **Codemagic** — pensado para Flutter, configuración rápida, incluye firma iOS.
- **GitHub Actions** con `runs-on: macos-latest`.
- **Bitrise**.

Subís el repo, el runner macOS hace `flutter build ipa` y te entrega el `.ipa` para TestFlight.

### Opción C — Mac remota / en alquiler
Servicios como **MacStadium** o **MacinCloud** te dan acceso a una Mac por hora/mes para hacer los builds.

> **Recomendación:** para empezar, validá todo en Android (ahora) y usá **Codemagic** cuando quieras tu primer build de iOS — es el menor esfuerzo desde Windows.

---

## Web (preview rápido en escritorio)
```powershell
flutter run -d chrome
```

## Windows (escritorio)
```powershell
flutter run -d windows
```

---

## Notas
- Las imágenes de demo vienen de Unsplash → requieren conexión a internet. El permiso `INTERNET` ya está en `AndroidManifest.xml`.
- Tema fijado en claro (`ThemeMode.light`); el tema oscuro ya existe — cambiá `themeMode` en [lib/main.dart](lib/main.dart) a `ThemeMode.system` para activarlo.
