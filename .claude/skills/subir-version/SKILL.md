---
name: subir-version
description: Bumps the app to a new release version (e.g. /subir-version 1.2.0 or /subir-version 1.2.0 obligatoria). Updates pubspec.yaml with the next build number and prints the checklist for .env, the APK and appConfig/android.
argument-hint: <X.Y.Z> [obligatoria]
disable-model-invocation: true
---

# /subir-version

Prepares a new release of Financial Between Us. Arguments: `$ARGUMENTS`.

Background (see «Versiones» in `CLAUDE.md`): the app compares **builds** (the `+N` of `pubspec.yaml`, Android's `versionCode`), not version names. Every release raises `+N` by one. The policy lives in the Firestore document `appConfig/android` (`minBuild`, `latestBuild`, `latestVersion`), which the user edits by hand in the console.

## Steps

1. **Parse the arguments.**
   - The first token is the new version and must match `^\d+\.\d+\.\d+$`. If it is missing or invalid, stop and answer: «Uso: `/subir-version X.Y.Z [obligatoria]` (ej.: `/subir-version 1.2.0`)».
   - The optional token `obligatoria` (case-insensitive) means the update is mandatory. Anything else is an error: show the usage line.

2. **Read the current version.** In `pubspec.yaml`, read the `version: A.B.C+N` line.
   - Compare `X.Y.Z` with `A.B.C` number by number (major, then minor, then patch; never as text).
   - **Greater:** go on to step 3.
   - **Equal:** do not edit anything. Say that `pubspec.yaml` already is `X.Y.Z+N` and jump to step 4 with build `N`.
   - **Lower:** stop and say that the version cannot go down (Android does not install a lower `versionCode` on top of a higher one).

3. **Bump `pubspec.yaml`.** Replace only that line with `version: X.Y.Z+M`, where `M = N + 1`. Touch nothing else. Do not run build_runner, `pub get`, or any other command.

4. **Check `.env` without exposing it.** It holds secrets: never read or print the whole file. Only run `grep -E '^VERSION=' .env`.
   - It already says `VERSION=X.Y.Z`: mark that item as done.
   - It says something else, the line is missing, or the file is missing: remind the user to set `VERSION=X.Y.Z`.
   - **Never edit `.env`**: the user changes it.

5. **Answer in Spanish** with this checklist, filled with the real values. Do not commit or push anything, and do not touch Firestore or the rules.

   ```
   Versión X.Y.Z (build M) lista en pubspec.yaml.

   1. .env → VERSION=X.Y.Z   [hecho | pendiente: cámbialo a mano]
   2. Compila el APK: flutter build apk --release
      → build/app/outputs/flutter-apk/app-release.apk
      Fírmalo con la misma llave de siempre o Android no lo instala encima.
   3. Manda el APK por el chat.
   4. Firebase Console → Firestore → appConfig/android (campos de tipo number):
        latestBuild   = M
        latestVersion = "X.Y.Z"   (string)
        minBuild      = …         (see below)
   ```

   - **Without `obligatoria`:** `minBuild` stays as it is. Explain that people with an older build will see «Hay una versión nueva» and can dismiss it.
   - **With `obligatoria`:** `minBuild = M`. Warn that it should be raised **after** the APK has been sent (step 3). From that moment, every build lower than `M` sees the blocking screen and the rules deny it the data, **including your own phone** until you install the new APK.
   - Remind that `minBuild` and `latestBuild` must be of type **number**: as text, the rules deny access to everyone.
   - If `git diff --stat HEAD -- firestore.rules` shows changes, add: «Esta versión cambia `firestore.rules`: publícalas con `firebase deploy --only firestore:rules` antes de mandar el APK».
   - End by suggesting that `flutter analyze` and `flutter test` be run before building the APK, if they were not run already.
