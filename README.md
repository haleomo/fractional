# fractional

A Flutter app for comparing imperial fractional measurements and finding nearby values.

## Getting Started

### Start the web server

From the project root, run:

```bash
flutter run -d web-server --web-port 3000
```

Then open http://localhost:3000 in your browser.

### Stop the web server

If the app is running in the foreground, press:

```text
Ctrl+C
```

If you started it in the background, stop it with:

```bash
pkill -f "flutter run -d web-server --web-port 3000"
```

### Useful commands

```bash
flutter analyze
flutter test
```

```bash
Use this command in the terminal:
lsof -i :8647

Then kill the process it shows with:
kill <PID>

If you want a one-liner:
lsof -ti :8647 | xargs kill

If that does not work, use:
kill -9 $(lsof -t -i :8647)

 flutter run -d web-server --web-port 8647
```
