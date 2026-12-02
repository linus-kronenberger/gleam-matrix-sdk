# Studienarbeit: Matrix-Server in Gleam

Dieses Repository enthält den praktischen und schriftlichen Teil der Studienarbeit
**„Vergleichende Implementierung eines Matrix-Servers in Gleam“** an der
DHBW Karlsruhe. Die Arbeit wird von Linus Kronenberger und Tom Lennert Sroka
verfasst.

Im Mittelpunkt steht die Implementierung eines Servers für das
[Matrix-Protokoll](https://spec.matrix.org/) mit
[Gleam](https://gleam.run/), einer statisch typisierten Sprache, die unter anderem
auf der Erlang-Laufzeit ausgeführt wird. Die schriftliche Ausarbeitung entsteht
mit [Typst](https://typst.app/).

## Aktueller Stand

Das Projekt befindet sich im Aufbau. Unter `server/` liegt das Fundament des
Servers auf Basis von **Wisp** und **Mist**. Das Routing ist auf die
Pfadsegmente der Matrix-Client-Server-API (`/_matrix/client/...`) umgestellt,
und JSON (`gleam_json`) ist als einheitliches Antwortformat festgelegt. Konkrete
Matrix-Endpunkte (Discovery, Login, Räume, Sync) sind noch nicht implementiert;
unbekannte Routen liefern die standardisierte Fehlerantwort `M_UNRECOGNIZED`.
Auch die Ausarbeitung unter `thesis/` ist in Arbeit.

## Wiki

Unser Wiki ist die Anlaufstelle für weiterführende Dokumentation zur Studienarbeit.

**Wiki-Link: TODO – hier ergänzen.**

<!-- TODO: Sobald die URL feststeht, den Platzhalter durch [Zum Projekt-Wiki](URL) ersetzen. -->

## Server lokal starten

Benötigt werden **Gleam** und **Erlang/OTP**. Unter macOS können beide mit
Homebrew installiert werden:

```sh
brew install gleam erlang
```

Vom Repository-Hauptordner aus:

```sh
cd server
gleam deps download
gleam run
```

Der Server lauscht auf Port **8080**. In einem zweiten Terminal lässt sich das
Fundament aufrufen:

```sh
curl -i http://localhost:8080/_matrix/client/unbekannt
```

Da noch keine Endpunkte implementiert sind, liefert jede Route die
standardisierte Matrix-Fehlerantwort mit Status `404`:

```json
{"errcode":"M_UNRECOGNIZED","error":"Unrecognized request"}
```

| Methode | Pfad | Aktuelles Verhalten |
| --- | --- | --- |
| beliebig | `/_matrix/client/...` | `404` mit `M_UNRECOGNIZED` (Endpunkte folgen) |
| beliebig | jeder andere Pfad | `404` mit `M_UNRECOGNIZED` |

Alle Antworten sind JSON. Zum Beenden im Server-Terminal `Ctrl+C` drücken.

Optional liest der Server die Umgebungsvariable `SECRET_KEY_BASE` für Wisp ein.
Ohne diese Variable nutzt der aktuelle Prototyp den im Quellcode hinterlegten
Fallback.

## Entwicklung

Die folgenden Befehle werden im Ordner `server/` ausgeführt:

```sh
gleam format --check src test
gleam test
gleam build
```

Die Testsuite prüft mit Gleeunit das Routing-Fundament: unbekannte Routen
liefern die Matrix-Fehlerantwort `M_UNRECOGNIZED`, und die früheren Todo-Routen
sind entfernt.

## Studienarbeit erstellen

Für die Ausarbeitung wird zusätzlich die Typst-CLI benötigt. Unter macOS:

```sh
brew install typst
```

Vom Repository-Hauptordner aus kann die PDF erstellt werden:

```sh
typst compile thesis/main.typ thesis/main.pdf
```

Für eine automatische Neuerstellung beim Bearbeiten:

```sh
typst watch thesis/main.typ thesis/main.pdf
```

Die Ausarbeitung verwendet die Vorlage
[`clean-dhbw` in Version 0.6.0](https://typst.app/universe/package/clean-dhbw/0.6.0/).
Beim ersten Build benötigt Typst Internetzugriff zum Laden der Vorlage und ihrer
Abhängigkeiten. PDF-Dateien werden im Repository über **Git LFS** verwaltet;
zum vollständigen Abrufen der vorhandenen PDF-Dateien muss Git LFS installiert
und mit `git lfs install` eingerichtet sein. Anschließend lädt `git lfs pull`
die Dateien.

## CI/CD

Die GitLab-Pipeline in `.gitlab-ci.yml` führt bei Pushes und Merge Requests
zwei parallele Build-Jobs aus. Bei offenen Merge Requests läuft nur die
Merge-Request-Pipeline, um doppelte Push-Pipelines zu vermeiden.

- `build_gleam`: Lädt die Abhängigkeiten aus `server/manifest.toml` und kompiliert
  den Server mit Gleam 1.19.2 auf der Erlang-Laufzeit.
- `build_thesis_pdf`: Kompiliert `thesis/main.typ` mit Typst 0.15.1 zu
  `thesis/main.pdf` und prüft, dass die PDF nicht leer ist.

Kompilierungsfehler lassen den jeweiligen Job und die Pipeline fehlschlagen.
Die PDF wird nach erfolgreichem Typst-Build für 30 Tage als GitLab-Artefakt
bereitgestellt. Im Merge Request ist sie über den Link **Thesis PDF** erreichbar,
alternativ über die Artefakte des Jobs `build_thesis_pdf`.
