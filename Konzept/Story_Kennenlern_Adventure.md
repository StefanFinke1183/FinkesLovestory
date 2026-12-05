# Alles begann mit einem Spaziergang
## Story- und Gamedesign-Dokument – Point-and-Click-Adventure

**Version:** 1.0 · **Sprache:** Deutsch · **Engine:** Godot 4.x, Forward+ · **Format:** 3D-Point-and-Click · **Spielzeit (Ziel):** 35–60 Minuten · **Ton:** romantisch, humorvoll, warm, mit leicht nostalgischem Sommer-2015-Gefühl.

> Dieses Dokument adaptiert die Kennenlerngeschichte von Stefan und Denise aus dem WhatsApp-Verlauf vom 2. bis 8. Juli 2015. Historisch belegte Dialoge sind als **[CHAT]** gekennzeichnet. Rätsel, Wege, Innenräume, direkte Gespräche und manche Inszenierungen sind **[FIKTION / SPIELMECHANIK]** und dürfen nicht als dokumentierte Tatsachen ausgegeben werden. Für die Spielfassung gelten zudem die vom Auftraggeber freigegebenen 3D-Charaktermodelle als verbindliche visuelle Referenz.

## 1. Kernidee

Der Spieler übernimmt zunächst Stefan und erlebt, wie aus einer scheinbar gewöhnlichen Verabredung im Sommer 2015 eine lebensverändernde Begegnung wird. Ein zweiter Blickwinkel zeigt später Denise bei ihren Renovierungsarbeiten. Der spielerische Höhepunkt ist die WhatsApp-Frage vom 8. Juli: „Als eine Freundin? Oder als meine Freundin?“ Das Finale ist nicht eine schwierige Prüfung, sondern die emotional verdiente Antwort: „Du darfst gerne meine Freundin sagen 😊“.

**Spieldesign-Prinzipien:** Keine Kämpfe, kein Game Over, kein Zeitdruck. Humorvolle, nachvollziehbare Gegenstandsrätsel; Dialoge und Umgebungen erzählen die Beziehung. Wenn Spieler stecken bleiben, geben Tagebuch, Hund oder Handy sanfte Hinweise. Keine Entscheidung verändert den historischen Kern der Geschichte. Optionale Antworten verändern nur Stimmung oder Zusatzdialoge.

## 2. Verbindliche Hauptfiguren und Kontinuität

- **Stefan (2015):** hellbraunes, leicht gewelltes Haar, blaugraue Augen, kurzer Bart; beim ersten Treffen dunkle Jacke über grauem Shirt, blaue Jeans, braune Schuhe; Sonnenbrille beim Aussteigen. Ein alter **grüner Opel Corsa** gehört zur Ankunftsszene.
- **Denise (2015):** blondes Haar, schwarze rechteckige Brille; beim ersten Treffen neutrales, einfarbiges T-Shirt, Jeans und bequeme Schuhe. Bei Renovierungsarbeiten ein graues T-Shirt und Jeans; Wechsel der Kleidung nur bei nachvollziehbarem Szenen-/Tageswechsel. Ihr Auto: **roter Citroën C1**.
- **Smoky:** brauner Hund, gehört zu Stefan.
- **Racker:** schwarz-weißer Hund, gehört zu Denise. Optionaler Begleiter im späteren Spielabschnitt.
- **Wichtige Quellenabweichung:** Im WhatsApp-Chat vom 3. Juli erwähnt Denise für das erste Treffen ausdrücklich einen anderen Hund („Rocky“ bzw. „den Hund meiner Eltern“) und schreibt, Racker werde Stefan erst in der folgenden Woche vorgestellt. Die bisherige Filmkonzeption zeigte Racker bereits beim ersten Treffen. **Für die historisch genauere Spielfassung ist am 3. Juli Rocky statt Racker vorgesehen.** Falls das ausdrücklich gewünschte filmische Bild mit Racker übernommen werden soll, im Spiel als **bewusste Dramatisierung** markieren und durch einen einfachen Konfigurationsschalter `first_meeting_dog = "Rocky" | "Racker"` austauschbar halten.
- **Verbindlich:** Gesichter, Frisuren, Körperproportionen, Brille und Hundedesigns über alle Szenen konsistent halten. Das vom Auftraggeber separat gelieferte Character Sheet ist die maßgebliche visuelle Quelle; die textlichen Angaben sind nur Ergänzungen.

## 3. Gameplay und Steuerung

- 3D-Szenen mit fixen bzw. sanft wechselnden filmischen Kameraansichten, Point-and-Click-Navigation auf NavMesh, Interaktions-Cursor und Hotspot-Hervorhebung.
- Linksklick: Gehen / Objekt verwenden / Gespräch beginnen. Rechtsklick: Untersuchen. Doppelklick: schneller laufen (optional). ESC: Pause, Einstellungen, Speichern.
- Inventar mit 6–10 Gegenständen; Kombinationsrätsel sparsam und logisch. Keine Pixel-Jagd.
- Handy-UI als zentrales Narrativ-Element: simulierte Chatansicht mit **originalgetreuem Nachrichtentext und Zeitstempeln**. Text kommt aus strukturierten Daten, nicht als KI-generiertes Bild. Spieler kann ein- und auszoomen und Nachrichten scrollen.
- Untertitel und Dialoglog, dezentes Musikthema, Rätselhinweise in drei Stufen, automatische Checkpoints und freies Speichern.
- Zielplattform Windows Desktop; Maus/Tastatur zuerst, skalierbare UI, Fenster-/Vollbildmodus.

## 4. Kapitelüberblick

| Kapitel | Zeit | Perspektive | Schauplätze | Kernmechanik |
|---|---|---|---|---|
| Prolog: Eine Nachricht | 2. Juli 2015 | Stefan | Wohnzimmer, Chat-UI | Chat lesen, Waldtreffpunkt verabreden |
| I: Ein heißer Sommertag | 3. Juli, tagsüber | Stefan | Wohnung, Flur, Auto, Parkplatz | Leine, Wasser und Sonnenbrille finden; Route klären |
| II: Das rote Backsteinhaus | 3. Juli, ca. 20 Uhr | Stefan | Waldparkplatz, grüner Corsa, roter C1 | Ankommen, Begrüßung und Hundekennenlernen |
| III: Der Spaziergang | 3. Juli, abends | Stefan | Waldweg, Weggabelung, Aussichtspunkt | Leinen- und Weg-Rätsel; Gespräche, kein Händchenhalten |
| IV: Immer noch wach | 3.–7. Juli | Stefan/Denise | Wohnungen, Chat-UI, kurze Erinnerungsvignetten | Nachrichten, kleine Alltagsepisoden, Beziehungsnähe |
| V: Eine Freundin oder meine Freundin? | 8. Juli, 12:54–12:57 | Stefan/Denise | Stefans Wohnzimmer, Renovierungsraum | Entscheidende Chatfrage und Antwort |
| Epilog: Zwei Herzen | 8. Juli | Beide | Geteilte Bildkomposition / Wald-Erinnerung | Finale, Abspann, Fotogalerie |

## 5. Ausführliche Szenen und Rätsel

### Prolog – Die erste Spur (2. Juli 2015)

**Intro:** Die Kamera fährt durch einen sommerlichen Wohnraum, landet auf einem Smartphone. Spieler liest den ersten Ausschnitt des Chats. Stefan und Denise entdecken gemeinsame Interessen, vor allem Hunde und Spaziergänge.

**[CHAT]** 02.07.15, 16:52 – Stefan: „Kennst du Gut Schede, da der Wald zwischen Wetter und Herdecke?“ 02.07.15, 17:06 – Denise: „Ja da gehe ich oft von herdecke aus spazieren“.

**Interaktion:** Im Nachrichtenverlauf die Hinweise *Wald*, *Parkplatz* und *rotes Steinhaus* markieren; eine einfache Karte des Gebiets öffnet sich. Kein falscher Weg möglich. Eine optionale Erinnerung an die Hundegespräche schaltet eine lustige Tagebuchnotiz frei.

**Kapitelende:** Stefan legt das Handy ab, die Kamera schwenkt zum Fenster; Bildschirmtitel „3. Juli 2015“.

### Kapitel I – Ein heißer Sommertag

**Szene A: Stefans Wohnung.** Sommerhitze. Smoky freut sich auf einen Spaziergang. Stefan muss das Haus verlassen, ist aber noch nicht vorbereitet.

**Rätsel I.1 – Spaziergang-Ausrüstung:** Finde Trinkflasche (Küche), Leine und optional Schleppleine (Garderobe), Sonnenbrille (Schreibtisch) und Autoschlüssel (Jackentasche). Die Gegenstände liegen in visuell klaren, untersuchbaren Bereichen. **Lösung:** Wasser + Leine + Schlüssel sind Pflicht; Sonnenbrille wird kurz vor der Abfahrt dramaturgisch ergänzt. Kein absurdes Kombinieren.

**Szene B: Verabredung.** Über das Handy erfährt der Spieler, dass die Verabredung nach Hitze, Hundeschule und Renovierung **spontan für etwa 20 Uhr** zustande kommt.

**[CHAT]** 03.07.15, 10:53 – Stefan: „Oder vielleicht heute Abend 😊“ · Denise: „Wie sieht es denn bei dir heute Abend aus?“ · 10:56 Denise: „Können wir ja ganz spontan verabreden ab wann du kannst!“

**Rätsel I.2 – Der Treffpunkt:** Auf einer Karte aus den Chat-Hinweisen die Ender Talstraße, die scharfe Kurve und das rote Backsteinhaus kombinieren. Die Lösung heißt: *kleiner Parkplatz am roten Backsteinhaus*. Hier wird absichtlich kein exakter realer Privatstandort rekonstruiert.

**[CHAT]** 03.07.15, 19:18 – Denise hofft, dass beide dasselbe rote Backsteinhaus meinen; Stefan bestätigt die scharfe Kurve. 19:52 schreibt er: „Sind da 😊“.

**Übergang:** Kurze interaktive Autofahrt als gestylte Montage; Spieler klickt Sehenswürdigkeiten an, keine Fahrsimulation.

### Kapitel II – Das rote Backsteinhaus

**Szene:** Waldparkplatz mit Stefans altem grünen Opel Corsa und Denises rotem Citroën C1. Abendlicht, Sommerzirpen, Waldgeräusche. Stefan steigt aus und nimmt die Sonnenbrille ab. Denise wartet. Die Begrüßung ist freundlich und vorsichtig; **eine kurze Begrüßungsumarmung ist als spielerische Inszenierung möglich, aber nicht aus dem Chat belegt**.

**Rätsel II.1 – Hunde beruhigt begrüßen:** Der Spieler wählt zwischen *erst Abstand halten*, *ruhig miteinander sprechen*, *Hunde direkt aufeinander zulaufen lassen*. Die Spielwelt lenkt zur respektvollen Variante: Abstand, lockere Leinen, gemeinsames Losgehen. Keine Bestrafung, keine Negativdarstellung der Hunde. **Historische Quelle beachten:** Bei der ersten Verabredung war nach Chatangabe Rocky mit dabei, nicht zwingend Racker.

**Dialogbeispiel [FIKTION]:**
- Denise: „Da bist du ja. Ich hatte schon Sorge, wir meinen zwei verschiedene rote Häuser.“
- Stefan: „Ich habe vorsichtshalber nach jeder scharfen Kurve geschaut.“
- Denise: „Dann sind wir ja jetzt schon zu zweit mit demselben Orientierungssinn.“
- Stefan: „Und mindestens einer von uns hat Leckerlis dabei.“

### Kapitel III – Der Spaziergang, der alles verändert

**Szene:** Ein dichter, romantisch ausgeleuchteter Waldweg mit drei begehbaren Teilabschnitten: Einstieg, Weggabelung, kleine Lichtung. **Die beiden laufen nebeneinander und lachen – noch kein Händchenhalten, kein Kuss.** Cinematische Kameraschwenks und Naturdetails.

**Rätsel III.1 – Der richtige Pfad:** Eine Wegkarte zeigt zwei Pfade. Hinweise aus einer alten Holztafel und dem Handy helfen, einen ruhigen Rundweg zu finden. Beide Wege führen letztlich weiter; der längere bietet Zusatzdialoge.

**Rätsel III.2 – Die lange Leine:** Eine verhedderte Schleppleine wird durch zwei einfache Interaktionen gelöst (stehen bleiben; Schlaufe abnehmen), ohne dem Hund weh zu tun. Der Dialog dreht sich humorvoll um die Menschen, nicht die Hunde.

**Gesprächsknoten:** Hunde, Musik, Lesen und Lieblingsfilme. Die Auswahl verändert Gesprächsdetails, aber nicht das Kennenlernen. Bonusdialog: Beide mögen es lieber grün als großstädtisch. Die Charaktere sollen sich auch im ruhigen Gehen sichtbar kennenlernen, statt ununterbrochen Rätsel zu lösen.

**Abschluss:** Ein ruhiger Aussichtspunkt; ein Vogel fliegt in **einer** Richtung durchs Bild. Kurz verweilen, dann Übergang auf den Heimweg. Keine körperliche Romantik vorwegnehmen.

### Kapitel IV – „War wirklich schön“ (3.–7. Juli)

**Szene A: Wieder zu Hause.** Stefan schreibt Denise, dass der Spaziergang schön war. Ein ruhiger Chat ist das emotionale Echo der Begegnung.

**[CHAT]** 03.07.15, 22:21 – Stefan: „So, bin zuhause. Ich hoffe, du bist auch gut angekommen. War wirklich schön 😊“ · 22:22 – Denise: „Ich fand es auch sehr schön ☺“.

**Szene B: Alltag und Wiedersehen.** Kurze spielbare Episoden (keine minutengenaue historische Rekonstruktion): Renovierungsarbeiten bei Denise, Hundegespräche, Hundeschule, spontane Nachrichten. Ein kleines Gesprächsalbum sammelt *gemeinsame Interessen*, *erste Wiedersehen* und *Vertrautheit*.

**Rätsel IV.1 – Erinnerungsalbum:** Drei durch Gespräche verdiente Erinnerungsstücke (Hundeleckerli, Waldkarte, Chatsymbol) in ein Album einsortieren; dies öffnet die letzte Szene. Als Option für Rätselverweigerer automatisch nach zwei Hinweisen lösen.

### Kapitel V – „Eine Freundin? Oder meine Freundin?“ (8. Juli 2015)

**Szene A – Stefan, mittags:** Stefan sitzt auf einem Sofa und starrt auf sein Smartphone. Ein innerer Monolog vermittelt Unsicherheit und Vorfreude. Spieler klickt auf *Frage formulieren* und wählt aus drei ähnlich freundlichen Formulierungen; die **historische Originalnachricht** wird unabhängig von der Wahl versendet. Deutliche Einblendung der Uhrzeit **12:54**.

**[CHAT, Originalnachricht]**
> 08.07.15, 12:54 – Stefan: „Ok, und noch eine letzte Frage 😂😂 wenn ich der Trainerin schreibe, ob du kommen kannst, wie stelle ich dich vor? Als eine Freundin? Oder als meine Freundin? 😳“

**Szene B – Denise bei der Renovierung:** Sie unterbricht die Arbeit, als ihr Handy vibriert. Eine 3D-Kamera zeigt zuerst ihre Reaktion, dann eine gut lesbare Nahansicht des Telefons **aus Denises Blickrichtung**, niemals unmotiviert frontal in die Kamera gehalten. Der Spieler kann die Nachricht in der echten UI mitlesen.

**Rätsel V.1 – Die Antwort:** Nach kurzem Dialog/innerem Monolog können Spieler eine freundliche Antwort antippen. Die Auswahl färbt ihre Stimmung, aber die tatsächliche historische Antwort wird immer klar und unverändert angezeigt. Keine romantische Entscheidung hinter einem Geschicklichkeitsrätsel verstecken.

**[CHAT, Originalantwort]**
> 08.07.15, 12:56 – Denise: „Du darfst gerne meine Freundin sagen 😊“

**Szene C – Stefan reagiert:** Auf seinem Handy trifft die Antwort ein. Leiser Herzschlag, die Musik setzt aus und kehrt sanft zurück. Stefan lehnt sich erleichtert zurück.

**[CHAT]** 12:56 – Stefan: „Jetzt pocht mein Herz 😃“ · Denise: „Meine auch😊😂“ · 12:57 – Stefan: „Eigentlich wollte ich das nicht per Whatsapp schreiben/fragen, aber ich konnte es gerade nicht mehr aushalten 😂“.

**Epilog:** Spieler kann noch zwei optionale Chatzeilen und Fotos aus einer später optional freigeschalteten Galerie ansehen. Abschlusstext: *„Manchmal beginnt eine große Geschichte mit einem Spaziergang. Und manchmal braucht es nur eine Frage.“* Danach Credits: „Für Denise – unsere Geschichte“.

## 6. Dialog- und Datenformat

Die narrativen Inhalte dürfen nicht fest in GDScript verdrahtet werden. Für jeden Dialog oder WhatsApp-Eintrag strukturierte Daten (`.json` oder `.tres`) mit `id`, `chapter`, `timestamp`, `speaker`, `text`, `is_historical_quote`, `source_date`, `conditions`, `effects`, `camera_cue` und optionalem `voice_id` verwenden.

Beispiel:

```json
{
  "id": "chat_2015_07_08_1256_denise",
  "chapter": "chapter_05",
  "timestamp": "2015-07-08T12:56:00",
  "speaker": "Denise",
  "text": "Du darfst gerne meine Freundin sagen 😊",
  "is_historical_quote": true,
  "source_date": "08.07.15",
  "conditions": ["stefan_question_sent"],
  "effects": ["relationship_confirmed"],
  "camera_cue": "denise_phone_over_shoulder"
}
```

## 7. Szenenarchitektur (Godot-Vorschlag)

```text
res://
  scenes/
    main_menu.tscn
    chapters/prologue.tscn
    chapters/ch01_home.tscn
    chapters/ch02_parking.tscn
    chapters/ch03_forest.tscn
    chapters/ch04_montage.tscn
    chapters/ch05_question.tscn
    ui/phone_ui.tscn
    ui/inventory_ui.tscn
    ui/dialogue_ui.tscn
  scripts/
    game_state.gd
    chapter_controller.gd
    player_click_controller.gd
    interaction_component.gd
    inventory_manager.gd
    dialogue_manager.gd
    quest_manager.gd
    save_manager.gd
  data/dialogues/
  data/quests/
  assets/characters/
  assets/environments/
  assets/audio/
```

Die Dateinamen sind eine Orientierung, kein Hindernis für eine bessere Architektur.

## 8. Visuelle Regie und Technik

**Renderer:** Godot 4.x **Forward+** / Vulkan, 3D-Navigation und Kameraführung. Stil: hochwertiger stilisierter 3D-Animationsfilm, warme Sommerpalette, filmisch statt hyperrealistisch. Es sollen **echte 3D-Szenen** sein, nicht nur auf flache Bilder gelegte unsichtbare Buttons.

- Ziel 1920×1080; verschiedene Seitenverhältnisse berücksichtigen; internes Render-Scaling je nach GPU.
- PBR-Materialien, weiche Schatten, SDFGI oder gebackene Beleuchtung nach Profil, WorldEnvironment, Tone Mapping, dezentes Glow, SSAO/SSIL nach Bedarf; Nebel/Volumetrik dosiert für Waldstimmung.
- Qualitätsprofile Niedrig/Mittel/Hoch/Ultra (Schatten, Auflösung, volumetrische Effekte, Sichtweite), keine übermäßigen Shaderkosten.
- Spieler kann Objekte klar erkennen; Licht und Postprocessing dürfen Hotspots und Texte niemals verdecken.
- Animationsqualität vor Polygonzahl: unaufdringliche Idle-Animationen, Blickkontakt, sinnvolle Hundebewegung, flüssige Kameras. Bei fehlenden Assets modulare Platzhalter mit gleicher Formensprache.
- Keine ungeklärte Verwendung geschützter Fremdassets, Markenlogos, proprietärer Filmfiguren oder fremder Musik. Freie Assets nur mit überprüfter Lizenz und Attributionsliste. Autos als erkennbare, generische Kleinwagen der Epoche modellieren; Markennamen können im Storytext stehen, echte Logos sind optional und nicht notwendig.

## 9. Audio

Instrumentales, lizenzrechtlich unbedenkliches Leitmotiv (Piano, sanfte Streicher), sommerliche Waldatmosphäre, Grillen, Laub, Hundepfoten, leises Handy-Vibrieren, UI-Feedback. Wenn keine lizenzfreien Originalsounds vorliegen, zunächst eigene einfache synthetische SFX oder stumme Platzhalter; keine heruntergeladenen urheberrechtlich problematischen Songs. Deutschsprachige Dialoge zunächst mit Untertiteln, optional später Sprachaufnahmen.

## 10. Projektumfang und Abnahme

**MVP:** Vom Startmenü bis zum Epilog vollständig spielbar, alle Kapitel anwählbar, funktionierendes Inventar, 4–6 nachvollziehbare Mini-Rätsel, originale Chattexte am 3. und 8. Juli, 3D-Waldparkplatz und Wald, Renovierungsraum, mindestens zwei Figuren und zwei Hunde mit stimmigem Design, Speicher-/Ladesystem, Optionen, Credits.

**Qualitätscheck:** (1) Alle Kernereignisse durchspielbar; (2) keine Sackgassen; (3) Gesichter/Kleidung/Hunde konsistent; (4) Nachrichtentext und Zeitstempel im UI korrekt; (5) Spiel läuft mit Forward+ und Qualitätsprofilen; (6) alle benutzten Assets lizenzrechtlich nachvollziehbar; (7) Reload eines Spielstands funktioniert; (8) Musik/Sounds lassen sich separat regeln; (9) Figur läuft nicht durch Hindernisse; (10) alle Kapitel haben Beginn und Abschluss.

**Offene künstlerische Entscheidung für den Auftraggeber:** Soll beim ersten Treffen der im Chat erwähnte Hund **Rocky** oder der im bisherigen Filmstoryboard gezeigte **Racker** vorkommen? Für den ersten Build `Rocky` als historisch wahrscheinliche Standardeinstellung nutzen, aber einfach umstellbar halten.

## 11. Historische Grundlage

Die historischen Aussagen stammen aus der vom Auftraggeber bereitgestellten Datei **`WhatsApp-Chat mit Schatz.txt`**, schwerpunktmäßig Nachrichten vom **2. bis 8. Juli 2015**. Das Chatarchiv enthält private Inhalte: nicht in öffentliche Repositories committen, nicht als vollständiges Asset ins Spiel kopieren, sondern nur benötigte und freigegebene Ausschnitte in die Dialogdaten übernehmen. Die spielerisch erfundenen Szenen und Gespräche sind bewusst dramaturgische Ergänzungen.
