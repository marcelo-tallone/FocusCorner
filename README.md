# FocusCorner

FocusCorner is a small macOS menu bar app for time-boxed work sessions. It shows a large white countdown timer in the top-right corner and can start tasks manually or from a weekly schedule.

## Run

```sh
swift run
```

The app appears as a timer icon in the macOS menu bar.

## Build

```sh
swift build
```

To create a local `.app` bundle:

```sh
sh scripts/build-app.sh
```

The generated app is written to:

```sh
.build/FocusCorner.app
```

To build and open the app:

```sh
sh scripts/run-app.sh
```

FocusCorner is a menu bar app. It does not appear in the Dock. Look for the `FC` timer item in the top menu bar.

## Install

To install FocusCorner in `/Applications` and open it:

```sh
sh scripts/install-app.sh
```

The installer closes any running FocusCorner process before replacing the app, then opens `/Applications/FocusCorner.app`.

Inside the menu bar popover, enable `Abrir al iniciar sesion` so macOS starts FocusCorner automatically after login.

## Current features

- Menu bar control.
- Floating countdown overlay in the upper-right corner.
- Overlay joins all Spaces and full-screen contexts.
- Manual start/stop for tasks.
- Pause/resume for the active timer.
- Per-task timer color.
- Duration picker with hours and minutes.
- Simple weekly schedule by weekday and time.
- UserDefaults persistence.
- Launch-at-login toggle.
- Notification and sound when a task finishes.

## Notes

This first version is intentionally simple. The next useful additions are a richer weekly editor, better visual preferences for the overlay, and a signed `.app` bundle.
