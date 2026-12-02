# Server

Voraussetzungen: Gleam und Erlang/OTP.
Unter macOS lassen sich beide mit Homebrew installieren:

```sh
brew install gleam erlang
```

## Start im Terminal

```sh
cd server
gleam run
```

Der Server ist unter <http://localhost:8080/todos> erreichbar. Mit `Ctrl+C` beenden.

## VS Code

Den Repository-Hauptordner in VS Code öffnen und die empfohlene Erweiterung
**Gleam** installieren. `gleam` und `erl` müssen im `PATH` von VS Code verfügbar
sein. Die Konfiguration bevorzugt die üblichen Homebrew-Verzeichnisse für die Tools.

- **Starten über `launch.json`:** Unter „Ausführen und Debuggen“
  **Gleam: Server starten** auswählen und `F5` drücken. Der Server startet über
  `gleam run` im integrierten Terminal und lässt sich mit `Shift+F5` oder `Ctrl+C`
  beenden.
- **Starten über Task:** `Terminal → Task ausführen → Gleam: Server starten`.

## Tests

```sh
gleam format --check src test
gleam test
gleam build
```

Die Testsuite enthält bislang einen einfachen Beispieltest.
Weitere Informationen zu den HTTP-Routen, zur Projektstruktur und zum Wiki
stehen im [README des Repositorys](../README.md).
