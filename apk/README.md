# apk/

Release artifacts are copied here after a build. Generated files — do not edit by hand.
See the [project README](../README.md) for the full description.

| File | Purpose |
|---|---|
| `expiry_alert-1.0.0.apk` | Install directly on a device |
| `expiry_alert-1.0.0.aab` | Upload to the Play Store |

```powershell
cd ..\Source-Code
flutter build apk --release
flutter build appbundle --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\expiry_alert-1.0.0.apk
Copy-Item build\app\outputs\bundle\release\app-release.aab ..\apk\expiry_alert-1.0.0.aab
```

Install on a connected phone with `adb install -r expiry_alert-1.0.0.apk`, or with
`flutter install` from `Source-Code/`.

Release builds currently use the Flutter debug signing config. Configure a production
keystore before publishing to a store. The binaries are large build artifacts and are
intentionally not committed to git.
