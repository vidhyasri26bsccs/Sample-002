# apk/

Release artifacts are copied here after a build and are **not committed** (see the repository `.gitignore`).

```powershell
cd ..\Source-Code

flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\caregivercare-1.0.0.apk

flutter build appbundle --release
Copy-Item build\app\outputs\bundle\release\app-release.aab ..\apk\caregivercare-1.0.0.aab
```

Install on a connected phone with `adb install -r caregivercare-1.0.0.apk`, or with
`flutter install` from `Source-Code/`.

Release builds currently use the Flutter debug signing config. Configure a production
keystore before publishing to a store.
