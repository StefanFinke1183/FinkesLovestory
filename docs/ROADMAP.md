# Roadmap & Abnahmekriterien – „Alles begann mit einem Spaziergang“

Stand: 05.12.2026 · Engine: Godot 4.7.2 (Mono-Build, Projekt nutzt ausschließlich GDScript) · Renderer: Forward+ (Vulkan)

## Ausgangslage (Sichtung)

| Punkt | Befund |
|---|---|
| Engine | `C:\Godot\Godot_v4.7.2-stable_mono_win64` (Editor + Console-Exe, Headless nutzbar) |
| Projekt | `finkes-lovestory/` war ein leeres Godot-4.7-Projekt (nur `icon.svg`) |
| Story | `Konzept/Story_Kennenlern_Adventure.md` (verbindlich) |
| Figuren | `Konzept/Bildreferenzen/Unser Liebesfilm_ Charakterdesign der Hauptfiguren.png` |
| Blender / Asset-Generator | nicht installiert → alle Modelle prozedural in GDScript |
| Export-Templates | nicht installiert → Export-Anleitung im README, kein Build erzeugt |
| WhatsApp-Volltext | **nicht** im Workspace; nur die in der Story zitierten Nachrichten werden genutzt |

## Meilensteine

1. **Fundament** – Autoloads (Daten, Spielzustand, Story/Effekte, Speichern, Einstellungen, Audio, Szenenfluss, UI), Eingabe, Theme. ✅
2. **Vertikales Slice** – Startmenü, Wohnzimmer, Smartphone-UI mit Originaltext, Click-to-Move auf NavMesh, erste Interaktion. ✅
3. **Kapitel** – Prolog, I (Wohnung + Autofahrt-Montage), II (Parkplatz), III (Wald), IV (Abend + Renovierung), V (Frage/Antwort, 3 Teile), Epilog + Abspann. ✅
4. **Look** – Umgebungen, Figuren, Hunde, Autos, Licht/Nebel/Postprocessing, Qualitätsprofile. ✅ (stilisiert, siehe Grenzen)
5. **QA** – Headless-Tests: Datenintegrität, Originalzitate, Szenenladen, NavMesh-Erreichbarkeit, automatisierter Durchlauf aller Kapitel, Save/Load. ✅
6. **Doku** – README, Lizenzen, Exportanleitung. ✅

## Abnahmekriterien (aus Story §10)

| # | Kriterium | Prüfung |
|---|---|---|
| 1 | Alle Kernereignisse durchspielbar | `tests/test_main.tscn` – automatischer Durchlauf aller Szenen |
| 2 | Keine Sackgassen | Durchlauf + jede Hotspot-Position per NavMesh erreichbar |
| 3 | Gesichter/Kleidung/Hunde konsistent | eine zentrale Figurendefinition `data/characters.json`, Outfits nur per Szenenwechsel |
| 4 | Nachrichtentext & Zeitstempel korrekt | Test vergleicht Chatdaten gegen `data/chats/historical_quotes.json` |
| 5 | Forward+ & Qualitätsprofile | `project.godot` (forward_plus, Vulkan); Test wendet alle 4 Profile an |
| 6 | Assets lizenzrechtlich nachvollziehbar | alle Meshes/Texturen/Sounds prozedural erzeugt, siehe README |
| 7 | Reload eines Spielstands | Test: Speichern → Zustand ändern → Laden → Vergleich |
| 8 | Musik/Sounds separat regelbar | Busse Master/Music/SFX/Ambience im Optionsmenü |
| 9 | Figur läuft nicht durch Hindernisse | Bewegung ausschließlich über NavigationAgent3D auf gebackenem NavMesh |
| 10 | Jedes Kapitel hat Beginn und Abschluss | Titelkarte zu Beginn, `*_done`-Flag + Übergang am Ende (Test) |
