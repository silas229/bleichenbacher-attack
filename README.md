# Bleichenbacher-Angriff auf RSA

[![Animo-Präsentation auf GitHub Pages](https://github.com/silas229/bleichenbacher-attack/actions/workflows/pages.yml/badge.svg)](https://silas229.github.io/bleichenbacher-attack/)

Dieses Repository ist ein Experiment: Aus einer fertigen Seminararbeit wird mit Typst eine Präsentation erstellt. Die Folien sind zugleich ein Animo-Deck mit Morphs für den Browser und ein Touying-Deck als PDF. Grundlage sind die Seminararbeit und deren Implementierung im Ordner `thesis/`.

Thema ist der Angriff nach Bleichenbacher auf RSA mit PKCS #1 v1.5 im SSL-v3-Handshake.
Die Folien enthalten Diagramme und Formeln. Die Erklärungen stehen in den Sprechernotizen.

## Seminararbeit und Implementierung

- `thesis/thesis.pdf`: Seminararbeit „Adaptive-Chosen-Ciphertext-Angriff auf RSA“ von Lennard Sonntag und Silas Meyer (Ostfalia, Mai 2025), eingereichte Fassung.
- `thesis/code/`: Python-Implementierung des Angriffs aus der Arbeit.
  - `rsa.py`: RSA und PKCS #1 v1.5.
  - `oracle.py`: Server als Padding-Orakel.
  - `main.py`: Angriff und Messreihe.
  - `visualize.py`: Auswertung und Diagramme.
  - Abhängigkeiten in `pyproject.toml` (Poetry).
  - Die Messdaten liegen in `thesis/code/results/`.

## Ausgaben

- `touying.pdf`: Präsentation mit 84 Seiten. Jeder Schritt einer Folie ist eine eigene Seite.
- `touying.pdfpc`: Sprechernotizen und Zeitbudget je Folie für pdfpc.
- `animo.html`: Präsentation für den Browser. Die Schritte einer Folie sind Morphs, zwischen den Folien gibt es einen harten Schnitt. Navigation mit Pfeiltasten oder Mausklick. Chrome oder Chromium zeigt die Morphs vollständig. Safari animiert Umrandungen nicht und blendet stattdessen über.
- `animo-handout.pdf`: Handout mit einer Seite pro Folie. Der Handshake hat zwei Seiten, weil der Ausschnitt dort scrollt.

## Aufbau

Jede Folie ist eine Funktion `szene(schritt)`, die beide Decks verwenden. Animo ersetzt die Szene bei jedem Schritt mit `morph()`, Touying zeigt jeden Schritt als Teilfolie. Der Handshake hat eine Kamera und scrollt den Ausschnitt: in Animo mit `pan`, in Touying durch einen verschobenen Ausschnitt.

Beim Morph liegt die neue Fassung einer Szene über der alten, unveränderte Elemente zeichnet Animo nur in der alten. Eine Fläche, die neu erscheint oder ihre Farbe ändert, verdeckt deshalb während des Übergangs unveränderten Text darüber. Flächen erscheinen darum zusammen mit ihrem Text oder wechseln die Farbe zusammen mit ihm. In „Intervall eingrenzen“ ist die aktuelle Formel groß und die vorigen klein. So wandern die Symbole der großen Formel in die nächste.

- `inhalt.typ`: Farben (Ostfalia-Palette), Titel, Zeitbudget und Sprechernotizen je Folie.
- `bausteine.typ`: Layout, Zeichenhelfer für CeTZ, Titelzeile und das Fenster für das Scrollen.
- `szenen-grundlagen.typ`, `szenen-handshake.typ`, `szenen-angriff.typ`, `szenen-folgen.typ`: Szenen der einzelnen Folien. Der Handshake ist mit Chronos gezeichnet, der Boxplot der Laufzeiten mit Lilaq aus `results.csv` und das Balkendiagramm zur Protokollunterstützung ebenfalls mit Lilaq, alle anderen Diagramme mit CeTZ.
- `szenen.typ`: Liste der Folien mit Anzahl der Schritte und Kamera.
- `touying.typ` und `animo.typ`: die beiden Decks.

## Neu erstellen

```sh
typst compile 'touying.typ' 'touying.pdf'
typst eval 'query(<pdfpc-file>).first().value' --in 'touying.typ' > 'touying.pdfpc'
typst compile --format html --features html 'animo.typ' 'animo.html'
typst compile 'animo.typ' 'animo-handout.pdf'
```

Das Titelbild ist KI-generiert. Verwendet werden die Schriften Barlow und Fontist. Ohne Barlow fallen die Decks auf Noto Sans (Touying) bzw. Arial (Animo) zurück. Mit [Fontist](https://www.fontist.org) lässt sich Barlow per `fontist install Barlow` installieren und mit `--font-path ~/.fontist/fonts` einbinden.

## Veröffentlichung

`.github/workflows/pages.yml` baut bei jedem Push auf `main` das Animo-Deck und veröffentlicht es als `index.html` auf GitHub Pages. Außerdem aktualisiert es ein rollierendes Vorab-Release `main-latest`. Pushes von `v*`-Tags erstellen Versions-Releases. Jedes Release enthält `touying.pdf`, `animo-handout.pdf` und `animo.html`.

Der Workflow installiert Barlow über Fontist und Typst 0.15.1. Alle Pakete, auch Animo, lädt Typst aus dem Typst Universe. In den Repository-Einstellungen muss unter *Pages → Build and deployment → Source* „GitHub Actions“ ausgewählt sein.
