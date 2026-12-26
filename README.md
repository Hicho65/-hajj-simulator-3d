# Hajj Simulator – Godot 4

Ein deutschsprachiger 3D-Lernsimulator für die Hadsch-Reise. Das Projekt befindet sich in aktiver Entwicklung.

## Aktueller Stand
- Third-Person-Figur mit flüssigerer Kameranachführung, einstellbarem Zoom und größenangepasster Touch-Steuerung.
- Für Handy-Querformat vorbereitet: HUD und Touch-Steuerung passen ihre Größe und Position an die Bildschirmbreite an; Android-Orientierung ist auf Landscape gesetzt (Querformat).
- Mobile Performance-Variante: weniger gleichzeitig dargestellte Pilger, gedrosselte Crowd-Animation und deaktivierte Schatten der Crowd; dynamische Sonnenschatten werden auf Mobilgeräten abgeschaltet.
- Vereinfachter Haram-Innenhof mit Kaaba, Arkaden, Kuppeln, Minaretten, Marmordetails und Palmen.
- Überarbeitete Pilgermenge mit unterschiedlichen Gewand- und Hauttönen, variierenden Kopfbedeckungen, Armen und Schulterdetails.
- Die Pilger bewegen sich in mehreren Umlaufbahnen mit leicht versetzten Geschwindigkeiten, dezentem Auf-und-ab-Schritt, gegengleichem Armschwung und leichter Körperbewegung; die mobile Variante bleibt auf eine kleinere Menge optimiert.
- Separate Lernbereiche für Miqat, Mina, Arafat, Muzdalifa und Jamarat.
- Mina-Zeltlager, Schattenbereiche in Arafat, Rastplätze in Muzdalifa und ein visualisierter Zugang zu den Jamarat.
- Acht Hadsch-Abschnitte mit erklärenden Texten und Ortswechseln.
- Beweglicher, beleuchteter Wegpunkt für den aktuellen Lernort.
- Erste Tawaf-Übungsmechanik mit Rundenzähler bis sieben vollständige Umkreisungen (noch ein Prototyp, kein religiöser Nachweis).
- Sa'i-Übungsmechanik mit markierter Strecke zwischen As-Safa und Al-Marwa und Zähler für sieben Wegstrecken (Prototyp).
- Jamarat-Lernübung: Am Eid-Abschnitt wird Jamrat al-Aqaba separat geübt; im Taschriq-Abschnitt folgt eine vereinfachte Übungssequenz an den drei markierten Säulen mit je sieben simulierten Würfen. Näheprüfung und Touch-Schaltfläche sind eingebaut; dies ist keine religiöse Anleitung oder Bestätigung einer gültigen Handlung.
- Zusätzliche goldene Details am Kaaba-Türbereich und an den Ecken.
- Verfeinerte Kiswah-Optik mit wiederholten geometrischen Goldornamenten (ohne erfundene religiöse Schrift) und dezente kreisförmige Marmoreinlagen im Hof.

## Starten
1. Godot 4.3 oder neuer öffnen.
2. **Import** wählen und den Projektordner auswählen (darin liegt `project.godot`).
3. Projekt öffnen und mit **F6/F5** starten.

## Steuerung
- Windows: WASD oder Pfeiltasten.
- Touch: große Richtungstasten unten rechts gedrückt halten; die Bewegung folgt der gedrehten Kamera. Kamera durch horizontales Wischen im freien Spielbereich drehen; Zoom über −/+ unten links. Das Informationsfenster lässt sich über „Infos“ ein- und ausblenden. Das Spiel startet im Querformat.
- Windows: Mausrad oder Q/E zum Heraus- und Heranzoomen.
- Die Schaltflächen **Zurück** und **Nächster Schritt** wechseln zwischen den Lernabschnitten.

## Wichtiger Hinweis
Dies ist weiterhin ein technischer und visueller Prototyp, noch kein fertiges Spiel. Die 3D-Modelle sind überwiegend prozedural erzeugte Platzhalter. Die Jamarat-Reihenfolge und Darstellung sind didaktisch vereinfacht und müssen vor Veröffentlichung fachlich geprüft werden. Die Hadsch-Abläufe unterscheiden sich je nach Hadsch-Form, Rechtsschule und persönlicher Situation. Religiöse Inhalte müssen vor einer Veröffentlichung anhand qualifizierter Quellen geprüft werden. Der Simulator ersetzt keine Gelehrtenberatung oder offizielle Reiseanweisungen.

## Handy-Unterstützung
Die Bedienoberfläche ist für Touch und Querformat vorbereitet. Zusätzlich erkennt das Spiel Mobilgeräte und nutzt dort eine leichtere Crowd-/Schatten-Konfiguration. Es gibt noch keinen fertigen Android-APK/AAB-Build und keine Geräteprüfung; die tatsächliche Bildrate muss auf dem Zielgerät gemessen werden. Dafür müssen in Godot Android-Exportvorlagen eingerichtet, ein Exportprofil erstellt und das Spiel auf mehreren Bildschirmgrößen getestet werden.

## Entwicklungsstand / technische Grenzen
Die Änderungen werden im Repository bereitgestellt. Ein tatsächlicher Starttest in einer lokalen Godot-Installation und ein Android-Build sind in dieser Entwicklungsumgebung nicht möglich und müssen anschließend auf einem Gerät geprüft werden.


### Spielfigur – Beine und Gangbild
- Sichtbare Unterschenkel und Sandalen ergänzen die Ihram-Silhouette.
- Die Beine schwingen gegenläufig zu den Armen; im Stillstand kehren sie weich in die Ruheposition zurück.
- Die Beinbewegung ist an denselben Bewegungstakt wie Oberkörper und Arme gekoppelt.


### Haram-Umgebung – Licht und Arkaden
- Warme, emissive Laternen an den äußeren Arkaden sorgen für zusätzliche visuelle Orientierung, ohne auf Mobilgeräten zahlreiche Echtzeit-Lichtquellen zu benötigen.
- Säulen erhielten abgestufte Sockel und umlaufende Zierbänder; feine Marmoreinfassungen rahmen den Innenhof.
- Die Pilgermenge wird nun gleichmäßig auf vier Umlaufbahnen verteilt. Desktop und Mobilgeräte nutzen jeweils passende Ringgrößen, damit die Figuren nicht in einem kleinen Winkelbereich zusammenlaufen.
