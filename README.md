# Prompt-Generator

Desktop-App von [werkflow.studio](https://werkflow.studio/werkzeuge/prompt-generator/) für Mac, Windows und Linux. Du wählst einen Anwendungsfall, klickst die Bausteine zusammen und kopierst den fertigen Prompt.

Dazu kommt, was die Webseite nicht kann:

- **Wiederfinden:** Suche mit `⌘K` / `Strg+K` (verzeiht Tippfehler), Favoriten, Zuletzt kopiert, gespeicherte Prompts.
- **Eigene Vorlagen:** eigene Anwendungsfälle mit Bausteinen bauen, am schnellsten als Kopie eines eingebauten Falls.
- **Flows:** mehrere Prompts als Schrittfolge, mit gemeinsamen Feldern und dem Ergebnis des vorigen Schritts als Grundlage.
- **Teilen:** Vorlagen, Flows und Prompts als `.werkflow-prompt`-Datei weitergeben. Import per Knopf, Ziehen ins Fenster oder Doppelklick.
- **Schnellsuche:** `⌥⌘P` / `Strg+Alt+P` öffnet die Suche über allen Programmen (in den Einstellungen änderbar). Dazu ein Symbol in der Menüleiste bzw. im Infobereich.

Alle Daten bleiben auf dem Rechner. Es gibt kein Konto und keine Telemetrie.

## Entwickeln

Voraussetzungen: Node 22, pnpm 11, Rust ab 1.94. Unter Linux zusätzlich `libwebkit2gtk-4.1-dev libappindicator3-dev librsvg2-dev patchelf`.

```bash
pnpm install
```

```bash
pnpm dev            # nur die Oberfläche im Browser, http://localhost:1420
```

```bash
pnpm tauri dev      # die echte App mit Fenster, Tray und Tastenkürzel
```

```bash
pnpm check && pnpm test
```

Der Vite-Server lauscht nur auf `localhost` (siehe `vite.config.ts`). `server.host` bitte nicht setzen, wegen CVE-2026-140097.

## Katalog

Die 50 Anwendungsfälle haben eine einzige Quelle: das Webseiten-Repo `werkflow-studio-website`. Nach einer Änderung dort:

```bash
pnpm katalog
```

Das kopiert Daten, Prompt-Logik, Bilder und Stile nach `src/katalog/`. Dort nie von Hand ändern. Der Test `test/katalog.test.ts` prüft, dass jeder Start-Prompt Wort für Wort dem der Webseite entspricht.

## Aufbau

| Ordner | Inhalt |
|---|---|
| `src/katalog/` | vom Webseiten-Repo übernommen, nur per `pnpm katalog` |
| `src/lib/` | Speicher, Suche, Vorlagen-Schema, Flows, Export/Import |
| `src/ansichten/` | die Seiten der App |
| `src/komponenten/` | Generator, Karte, Palette, Seitenleiste, Dialoge |
| `src/styles/app.css` | App-Stile, nur mit den Tokens aus `src/katalog/tokens.css` |
| `src-tauri/` | Rust-Hülle: Dateien öffnen, eine Instanz, Tastenkürzel, Schnellfenster, Tray |

## Veröffentlichen

1. Version in `package.json`, `src-tauri/Cargo.toml` und `src-tauri/tauri.conf.json` anheben.
2. Tag setzen und pushen, zum Beispiel `git tag v0.2.0 && git push --tags`.
3. GitHub Actions baut die Installer und legt einen Release-Entwurf an. Dateien kurz prüfen, dann veröffentlichen.

### Mac-App signieren

GitHub Actions baut die Mac-App ohne Signatur, solange keine Apple-Secrets hinterlegt sind (Liste in `.github/workflows/release.yml`). macOS blockiert sie dann beim ersten Öffnen. `pnpm mac:signieren` baut deshalb lokal eine signierte und von Apple geprüfte `.dmg`, die im Release die unsignierte ersetzt. Zertifikat und Apple-Zugang liegen nur im Schlüsselbund, die einmalige Einrichtung steht oben in `scripts/mac-signieren.sh`.
