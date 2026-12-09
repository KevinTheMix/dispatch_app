# Dispatch App

Flutter mobile app acting as a HTTP remote controller for the [FilesDispatcher](https://github.com/KevinTheMix/FilesDispatcher) (.NET backend Web)API.

![Dispatch app main screen](dispatch_app.png "Main screen")

## Install

Pass the backend's address (IP:port) at build time with `--dart-define`:

* `flutter run --release --dart-define=BACKEND_AUTHORITY=<ip>:<port>`

The value is compiled into the app, so rebuild it if the address changes. Without it, the app uses a placeholder address.
