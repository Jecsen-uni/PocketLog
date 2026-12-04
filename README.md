# PocketLog

PocketLog is a personal finance tracker with a Flutter app in `frontend/` and a Node.js API gateway, services, and MySQL schema in `backend/`.

## Run locally

Install Flutter 3.44 or later, Node.js 24, and Docker with Compose. Start the backend from the repository root.

```sh
node scripts/setup-local.mjs
docker compose up --build --wait
```

The setup script generates local keys and a database password in the ignored `.env` file. It preserves the file on subsequent runs. Compose publishes the API at `http://localhost:3000` and the local test inbox at `http://localhost:8025`. MySQL and the individual services communicate on the Docker network.

In another terminal, run the Flutter web app.

```sh
cd frontend
flutter pub get
flutter run -d chrome --web-hostname localhost --web-port 5173
```

On Windows, use `-d edge` if you have Microsoft Edge instead of Chrome. Flutter may require Windows Developer Mode for plugin symlinks. The web origin defaults to `http://localhost:5173`; update `WEB_ORIGIN` in `.env` if you change the host or port.

If port 3000 is in use, set `API_PORT=3010` in `.env` and append `--dart-define=API_BASE_URL=http://localhost:3010` to the web command. Use the same API port in `GOOGLE_CALLBACK_URL` if you configure Google sign-in.

Sign up with a test email address and open the Mailpit inbox to retrieve the verification code. Use the name you registered with in the username field when logging in. Mailpit captures the email locally.

For Android emulator development, use `flutter run -d <device-id>`. The debug app uses `http://10.0.2.2:3000` by default. To use another API, pass `--dart-define=API_BASE_URL=https://your-api.example`. For a physical device using a local gateway, publish it on a reachable address via `API_BIND_ADDRESS` and use that address in `API_BASE_URL`. Use HTTPS for a release build.

Run `docker compose down` from the root to stop the stack. MySQL data and uploaded avatars persist in Docker volumes. The MySQL scripts initialize an empty volume on its first start.

## Optional Google sign-in

Set `GOOGLE_CLIENT_ID` and `GOOGLE_CLIENT_SECRET` in `.env` and pass the same public client ID to Flutter with `--dart-define=GOOGLE_CLIENT_ID=...`. Register `GOOGLE_CALLBACK_URL` as the authorized redirect URI in your Google project and add the frontend's origin as an authorized JavaScript origin for web account linking. `GOOGLE_APP_REDIRECT_URL` controls where the API sends the browser after the Google callback. Use the web app URL for web or `pocketlog://auth-callback` for Android.

## Source

The combined repository starts from the frontend and backend `main` snapshots at `06534ed` and `8e04072`. The original repositories retain their histories. [Frontend source](https://github.com/Pteraaaa/SoftEng_Kel10) · [Backend source](https://github.com/MarcelinuZz/PocketLogBackend)
