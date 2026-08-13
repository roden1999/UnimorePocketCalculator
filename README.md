# Unimore Pocket Calculator

A native Flutter rebuild of the Unimore mobile calculator used for metal coil and sheet calculations.

## Development

```powershell
flutter pub get
flutter test
flutter run
```

## Play Store bundle

The original Blazor/MAUI project and upload keystore are preserved in `Blazor Legacy`. The build script uses Flutter from `PATH` or from the sibling `..\flutter` SDK installed during migration:

```powershell
.\tool\build_play_store.ps1
```

The signed bundle is written to `build\app\outputs\bundle\release\app-release.aab`.

Run `tool\build_play_store.ps1` to reproduce the signed Play Store bundle. The locally verified release is documented in `release\README.md`.

See `MIGRATION_NOTES.md` for the behavior mapping and release checklist.
