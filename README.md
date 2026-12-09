# Notizbuch

Digitale Notizbücher für das iPad mit Apple Pencil – eine einzige Datei (`index.html`), die im Browser läuft.

## Funktionen

- Eigene Notizbücher mit farbigen Einbänden, Suche und Sortierung (zuletzt geändert, neu, Name, eigene Reihenfolge)
- Seitenübersicht pro Notizbuch, einzelne Seiten öffnen, blättern, duplizieren, verschieben
- Lange Seiten, die sich nach unten verlängern lassen; Zoom mit zwei Fingern, Buttons oder Trackpad
- Apple Pencil mit Druckstärke; sobald der Pencil erkannt wird, scrollen und zoomen die Finger
- Pinsel: Füller, Bleistift, Marker, Textmarker, Kalligrafie, gestrichelt, Neon, Spray; Radierer, Rückgängig/Wiederholen
- Unterstreichungen: gerade, doppelt, Welle, Zickzack, Striche, Punkte, Marker
- Formen (Kreis, Rechteck, Dreieck, Raute, Stern, Herz, Sprechblase, Linie, Pfeil) und Diagramme (Balken, Linie, Torte, Ring)
- Text per Tastatur mit 11 Schriften (alle mit kyrillischen Buchstaben)
- Handschrifterkennung: Handschrift einrahmen, Claude wandelt sie in Text um – in Druckschrift, einer zur Handschrift passenden Schrift oder einer frei gewählten
- Fotos einfügen: aus der Galerie, aus der Zwischenablage (z. B. in Safari kopiert) oder per Ziehen aus einer anderen App
- Sticker aus eigenen Fotos: Motiv umfahren, optional weißer Rand; auf der Seite frei um 360° drehen, skalieren, spiegeln; beim Ausschneiden lässt sich mit „Інше фото“ ein anderes Foto wählen
- Papier: liniert, kariert, gepunktet oder blanko, in vier Farben

## Benutzen

`index.html` im Browser öffnen (am iPad in Safari). Es wird nichts installiert und kein Build-Schritt benötigt.

## Einschränkungen

- Die Daten werden im Browser (IndexedDB) auf diesem Gerät gespeichert, es gibt keine Synchronisierung zwischen Geräten.
- Die Handschrifterkennung funktioniert nur, wenn die Seite als Artefakt in Claude geöffnet ist.
- Der Hintergrund eines Fotos wird nicht automatisch entfernt, das Motiv wird von Hand umfahren.
