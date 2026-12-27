# Hajj Simulator · Godot 4

Unter **Mekka erkunden → Kaaba kennenlernen** öffnest du elf Kameraansichten. Mit **Abendlicht** wechselst du die Beleuchtung. Die Ornamente sind stilisiert. Der Hinweis auf Sure 22, Vers 32 stammt aus der bereitgestellten Nurtur-Vorlage.

Über **Mekka erkunden** und **Medina erkunden** gelangst du direkt zu den beiden Höfen. **Zurück** bringt dich ins Menü. Mit **Reise fortsetzen** kehrst du an deine vorherige Position zurück. Beide Orte sind freie, verkleinerte 3D-Nachbildungen. Die Uhr zeigt eine feste Beispielzeit. Medina ist ein separater Besuch außerhalb der Lernroute.

Wähle im Startmenü **Nur Umra** (10 Schritte) oder **Hadsch · Tamattu** (20 Schritte). Unter **Direkt üben** kannst du Wudu, Ghusl und zwei Rakʿat ansehen, drehen, pausieren und wiederholen. **Lernen** öffnet das Menü unterwegs. Die vier sunnitischen Profile ändern ausgewählte Hinweise und die Handhaltung beim Stehen. Die App speichert die Auswahl lokal. Ein Wechsel der Route startet die Reise neu.

Eine deutschsprachige 3D-Lernreise mit 20 Schritten an acht Stationen. Das Beispiel folgt einer vereinfachten Tamattu-Reise. Du startest am Miqat mit einer Reisetasche. Bestätige die Vorbereitung über **Jetzt handeln**, gehe zum Kleiderregal und bestätige **Kleidung anlegen**. Die Spielfigur trägt danach die weißen Tücher.

![Vier Figuren aus der Lernreise](docs/models/pilger.jpg)

Die Bilder hier sind Blender-Ansichten der Spielmodelle mit eigener Beleuchtung. Im Spiel kommen die Godot-Materialien, der Wegweiser und die Bedienelemente hinzu.

## Ausprobieren

1. Entpacke die Projekt-ZIP in einen eigenen Ordner.
2. Öffne Godot 4.3 oder neuer und importiere die Datei `project.godot`.
3. Starte das gesamte Projekt mit **Play** oder **F5**.

| Aktion | Touch im Querformat | PC |
|---|---|---|
| Gehen | Joystick links ziehen | WASD oder Pfeiltasten |
| Umschauen | Im freien Bereich rechts wischen | Rechte Maustaste halten und ziehen |
| Zoom | Plus und Minus rechts | Mausrad oder Q und E |
| Handeln | Goldene Taste unten rechts | Anklicken oder F |
| Lernkarte schließen | Zurück | Zurück oder Esc |

**Zum Ziel drehen** richtet die Kamera aus. In Reichweite öffnet **Jetzt handeln** eine Karte. Erst die Bestätigung zählt den Lernschritt. Beim Tawaf lässt sich die Laufhilfe einschalten. Eine eigene Richtungsbewegung beendet die Hilfe. Beim Sa’i zählt jede Strecke von einem Ende zum anderen. In Muzdalifa sammelst du sieben Steine. An den Jamarat wartest du nach jedem Wurf, bis der Stein gelandet ist.

**Infos** öffnet auf dem Handy die Ortswahl und die Einstellung für Sonnenschatten. Mit **Ort wechseln** kannst du Abschnitte überspringen. Das setzt die laufende Übung zurück. Der Fortschritt gilt für die aktuelle Sitzung.

## Ansichten und 3D-Modell

| [Miqat](docs/models/miqat.jpg) | [Moscheehof](docs/models/hof.jpg) | [Mina](docs/models/mina.jpg) |
|---|---|---|
| ![Miqat](docs/models/miqat.jpg) | ![Moscheehof](docs/models/hof.jpg) | ![Mina](docs/models/mina.jpg) |

[**Pilgrim.glb**](docs/models/Pilgrim.glb) enthält die Spielfigur im Ihram mit 16 Gelenken und den vier Animationen Idle, Walk, Pickup und Throw. Die Datei lässt sich in Blender öffnen. Das Spiel erzeugt die Figuren direkt aus `scripts/pilgrim_mesh.gd` und `scripts/pilgrim.gd`. Der Ordner mit den Ansichten und dem GLB-Export ist vom Godot-Import ausgeschlossen.

Die zehn Varianten umfassen zwei Outfits der Spielfigur und acht Modelle für die Menge. Figuren derselben Variante teilen sich die Geometrie. Am Hof sind bis zu 28 Figuren auf Mobilgeräten und 52 am PC aktiv. An den übrigen Orten wird ein Teil dieser Figuren wiederverwendet.

## Entwicklung

Im Projektordner mit einer Godot-Installation im Suchpfad ausführen. Die ersten fünf Befehle testen die Steuerung, die Lernreise, die automatische Umrundung und die 3D-Modelle. Der letzte Befehl erzeugt den GLB-Export neu.

```sh
godot --headless --fixed-fps 60 -s tests/academy.gd -- --touch
godot --headless --fixed-fps 60 -s tests/smoke.gd -- --touch
godot --headless --fixed-fps 60 -s tests/journey.gd -- --touch
godot --headless --fixed-fps 60 -s tests/ring.gd -- --touch
godot --headless --fixed-fps 60 -s tests/models.gd -- --touch
godot --headless -s tools/export_pilgrim.gd
```

Der Durchlauf der Lernreise simuliert die Positionen und betätigt die Schaltflächen. Der Rundgangstest nutzt die Bewegungsphysik. Godot 4.3 meldet im grafiklosen Modus beim Beenden Mesh-Fehler, die auch mit einer einzelnen Box reproduzierbar sind. Für den grafischen Test am PC mit Touch-Oberfläche dient `godot -- --touch`.

## Grenzen des Prototyps

Die Orte sind gestalterisch vereinfacht und die Distanzen verkürzt. Auch die Rituale sind vereinfacht. Hadsch-Formen, Rechtsschulen und persönliche Umstände können zu abweichenden Abläufen führen. Die Inhalte benötigen vor einer Veröffentlichung eine fachliche Prüfung. Eine Bestätigung im Spiel trifft keine Aussage über die religiöse Gültigkeit einer Handlung.

Die ZIP enthält das Godot-Projekt. Eine installierbare Android-App und eine Messung der Bildrate auf einem echten Smartphone stehen noch aus.

## Grundlagen der Lernkarten

- [Wudu, Sahih al-Bukhari 159](https://sunnah.com/bukhari:159) und [Ghusl, 248](https://sunnah.com/bukhari:248)
- [Islamic Relief UK zum Gebetsablauf](https://www.islamic-relief.org.uk/resources/knowledge-base/five-pillars-of-islam/salah/how-to-pray-salah/)
- [Differences in Fiqh Made Easy, PDF-Seiten 31–34 und 114](https://raleighmasjid.org/wp-content/uploads/2019/01/Differences_in_Fiqh_Made_Easy.pdf)
- [Muslim Hands zu Umra und Hadsch](https://muslimhands.org.uk/media/24fm024k/guide-to-umrah-and-hajj-1.pdf)

Die Lernfigur zeigt vereinfachte Haltungen eines Mannes. Wasser, Finger und Fußstellungen sind schematisch. Der Intimbereich bleibt bedeckt. Die kurzen Sprechhilfen sind keine vollständigen Gebetstexte. Das ältere Vorschaubild des Hofs zeigt noch den vorherigen Stand.
