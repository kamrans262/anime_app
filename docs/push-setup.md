# Optional Firebase Cloud Messaging setup

Android app package: com.donghua4all.www. iOS bundle: com.donghua4all.www.
Firebase project: Anime App (`anime-app-75053`), project number `917028749078`. Registered Android Firebase app ID: `1:917028749078:android:03a1373535f16d415d5a37`.
The application ID changed from the earlier development identifier; the operating system installs this as a separate app with separate local data.
The app uses FCM registration tokens, matching the existing Laravel /api/v1/devices contract. Firebase Authentication is not needed; Laravel remains responsible for user accounts.

## Android (Windows)

1. In Firebase Console > Anime App > Project settings > Your apps, select the existing Android app com.donghua4all.www. Download google-services.json. Do not register a duplicate app.
2. Put the file at android/app/google-services.json. The Gradle Google Services plugin applies when the file exists. Do not duplicate plugin declarations or add another Firebase Authentication implementation.
3. In PowerShell from the Flutter repository: flutter pub get; flutter run --dart-define=ENABLE_PUSH=true
4. Sign in, open Profile > Notifications, enable Push preference, tap Enable / retry device notifications, and allow the OS permission.
5. Check Device push status. The app requests a token only for an authenticated member with the push preference and permission enabled. It registers with PUT /api/v1/devices; the returned push_configured flag distinguishes device registration from actual server setup. Foreground messages refresh the inbox; notification taps open the authenticated inbox. Android foreground system banners are not implemented. Background notification payloads are handled by FCM.

For iOS on macOS: register the matching bundle ID, add GoogleService-Info.plist to the Runner target through Xcode, enable Push Notifications and Background Modes (Remote notifications and Background fetch), upload your APNs key in Firebase Cloud Messaging settings, use a signed physical device, and run with the same ENABLE_PUSH flag. The app waits for an APNs token before requesting an FCM token. Retry device registration if it is still pending.

Client configuration files stay local. The CI build needs no Firebase credentials and uses the default disabled feature flag. The Firebase service-account private key belongs ONLY on the Laravel server. Never put it inside the Flutter app or GitHub. Enabling the app-side integration does not configure Laravel's FCM sender. Verify backend sending and physical device delivery separately.

On logout, local FCM token deletion is best-effort and the existing backend session revocation removes the registration relationship. Offline logout cannot guarantee instant server-side revocation.
