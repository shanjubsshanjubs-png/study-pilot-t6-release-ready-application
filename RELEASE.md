# StudyPilot - Release guide (T6)

## 1. Before building

1. **App name:** open `android/app/src/main/AndroidManifest.xml` and set `android:label="StudyPilot"` inside the `<application` tag.
2. **Internet permission (required for release builds):** in the same file, add this line just above `<application`:

   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   ```

   Without it the release app cannot reach the API or the AI service.
3. **Version:** `pubspec.yaml` has `version: 1.0.0+1` (version name + build number). Increase it for every new release.
4. **Quality checks:**

   ```
   flutter analyze
   flutter test
   ```

## 2. Build the release APK

```
flutter build apk --release
```

The file is created at `build\app\outputs\flutter-apk\app-release.apk` (about 20 MB). Copy it to the phone (USB or WhatsApp) and install it.

Smaller per-device APKs: `flutter build apk --release --split-per-abi`.

## 3. Alternative: release web build

```
flutter build web --release
```

Output: `build\web`. Useful as proof of a production build if the Android build cannot run on the machine.

## 4. Signing

By default Flutter signs the release APK with the debug key, which is fine for an internship demo. Publishing to the Play Store needs your own keystore:

1. Create one with `keytool -genkey -v -keystore studypilot.jks -keyalg RSA -keysize 2048 -validity 10000 -alias studypilot`
2. Reference it from `android/key.properties` and `android/app/build.gradle`
3. **Never upload the keystore or its passwords to GitHub**

## 5. Release checklist

- [ ] `flutter analyze` shows no errors
- [ ] `flutter test` passes
- [ ] Manual test cases in `docs/TEST_CASES.md` completed
- [ ] No API keys or passwords in the code
- [ ] App name, version and INTERNET permission set
- [ ] Release APK installed and tested on a real phone

## 6. If the Android build stalls

The first build downloads Gradle and Android libraries. On a weak connection use a phone hotspot, or download `gradle-9.3.1-bin.zip` in the browser and point `android/gradle/wrapper/gradle-wrapper.properties` at it with a `file:///` URL.
