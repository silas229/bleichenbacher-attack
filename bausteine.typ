#import "@preview/cetz:0.4.2": canvas, decorations, draw
#import "inhalt.typ": *

// Größe einer Szene in cm (1 CeTZ-Einheit = 1 cm)
#let szenen-breite = 26
#let szenen-hoehe = 12.0

// Lage der Szene auf der Folie. Beide Decks nutzen dieselben Maße.
#let folie-breite = 28.44cm
#let folie-hoehe = 16cm
#let folien-rand = 1.2cm
#let titel-hoehe = 1.5cm
#let szene-oben = 2.95cm
#let szene-fenster = szenen-hoehe * 1cm

// Variablen in Formeln, immer in ihrer Farbe
#let vm = text(fill: rot, $m$)
#let vmp = text(fill: rot, $m'$)
#let vc = text(fill: gruen, $c$)
#let vcp = text(fill: gruen, $c'$)
#let vs = text(fill: orange, $s$)
#let vsi = text(fill: orange, $s_i$)
#let vr = text(fill: hellblau, $r$)
#let vri = text(fill: hellblau, $r_i$)
#let vs1 = text(fill: orange, $s_1$)
#let vsi1 = text(fill: orange, $s_(i-1)$)

// Bytes und Hexwerte in Festbreitenschrift
#let mono(inhalt) = text(font: ("JetBrains Mono", "Courier New", "DejaVu Sans Mono"), inhalt)

// Eine Szene ist ein Canvas fester Größe. Der unsichtbare Rahmen hält die Größe in jedem Schritt gleich.
#let szene(inhalt, hoehe: szenen-hoehe) = canvas(length: 1cm, {
  draw.rect((0, 0), (szenen-breite, hoehe), stroke: none)
  inhalt
})

// Text an einer Position. Mehrzeiliger Text wird zentriert.
#let t(pos, body, size: 19pt, fill: blau, anchor: "center", weight: "regular", ausrichtung: center) = draw.content(
  pos,
  align(ausrichtung, text(size: size, fill: fill, weight: weight, body)),
  anchor: anchor,
)

#let kontur(farbe, dicke: 1.4pt, gestrichelt: false) = (
  paint: farbe,
  thickness: dicke,
  dash: if gestrichelt == true { "dashed" } else if gestrichelt == false { none } else { gestrichelt },
)

#let kachel(a, b, fill: blau-hell, stroke: blau, dicke: 1.4pt, radius: 0.3) = draw.rect(
  a,
  b,
  fill: fill,
  stroke: kontur(stroke, dicke: dicke),
  radius: radius,
)

#let pfeil(a, b, farbe: blau, dicke: 1.8pt, gestrichelt: false) = draw.line(
  a,
  b,
  stroke: kontur(farbe, dicke: dicke, gestrichelt: gestrichelt),
  mark: (end: "stealth", fill: farbe, scale: 0.9),
)

// Bogen über einer Linie bei y von x1 nach x2. Überschreitet x2 das Ende der Linie, läuft der Bogen
// links bei x = links wieder herein, denn die Linie ist ein Ring (Rechnen modulo n).
#let bogen(x1, x2, y, hoehe, farbe: blau, dicke: 1.8pt, gestrichelt: false, ende: none, links: 0, spitze: true) = {
  let st = kontur(farbe, dicke: dicke, gestrichelt: gestrichelt)
  let marke = if spitze { (end: "stealth", fill: farbe, scale: 0.8) } else { none }
  let cx = (x1 + x2) / 2
  let rx = (x2 - x1) / 2
  if ende == none or x2 <= ende {
    draw.arc((cx, y), start: 180deg, stop: 0deg, radius: (rx, hoehe), anchor: "origin", stroke: st, mark: marke)
  } else {
    let w = calc.acos((ende - cx) / rx)
    draw.arc((cx, y), start: 180deg, stop: w, radius: (rx, hoehe), anchor: "origin", stroke: st)
    draw.arc(
      (cx - (ende - links), y),
      start: w,
      stop: 0deg,
      radius: (rx, hoehe),
      anchor: "origin",
      stroke: st,
      mark: marke,
    )
  }
}

// Eine Byte-Zelle: Kästchen mit Inhalt.
#let zelle(x, y, w, h, inhalt, fill: white, rand: blau, farbe: blau, size: 21pt, dicke: 1.3pt) = {
  draw.rect((x, y), (x + w, y + h), fill: fill, stroke: kontur(rand, dicke: dicke))
  t((x + w / 2, y + h / 2), inhalt, size: size, fill: farbe, weight: "bold")
}

// Geschweifte Klammer unter einer Zeile.
#let klammer(x1, x2, y, farbe: blau, tiefe: 0.35) = decorations.brace(
  (x2, y),
  (x1, y),
  amplitude: tiefe,
  stroke: kontur(farbe, dicke: 1.6pt),
)

// Titelzeile: Titel links, Abschnitt rechts, darunter eine dünne Linie. Die Höhe ist fest, die Linie liegt unten.
#let titelzeile(titel, abschnitt) = block(width: 100%, height: titel-hoehe)[
  #align(bottom)[
    #stack(
      dir: ttb,
      spacing: 0.15cm,
      grid(
        columns: (1fr, auto),
        align: (left + bottom, right + bottom),
        text(fill: blau, size: 27pt, weight: "bold")[#titel], text(fill: grau, size: 15pt)[#abschnitt],
      ),
      line(length: 100%, stroke: 1.5pt + blau),
    )
  ]
]

// Seitenzahl unten rechts
#let seitenzahl(nummer) = text(size: 12pt, fill: grau)[#nummer]

// Titel und Seitenzahl als Ebene vor der Folie. Die weißen Streifen verdecken Inhalt, der beim Scrollen
// über den Rand der Szene läuft.
#let rahmen(titel, abschnitt, nummer) = {
  place(top + left, rect(width: 100%, height: szene-oben, fill: white, stroke: none))
  place(top + left, dx: folien-rand, dy: folien-rand, block(width: folie-breite - 2 * folien-rand, titelzeile(
    titel,
    abschnitt,
  )))
  place(bottom + left, rect(width: 100%, height: folie-hoehe - szene-oben - szene-fenster, fill: white, stroke: none))
  place(bottom + right, dx: -folien-rand, dy: -0.45cm, seitenzahl(nummer))
}

// Sichtbarer Ausschnitt einer Szene im Touying-Deck. Das entspricht dem Viewport von Animo.
#let fenster(inhalt, kamera: 0) = box(
  width: szenen-breite * 1cm,
  height: szene-fenster,
  clip: true,
  place(top + left, dy: -kamera * 1cm, inhalt),
)

// Raute für Entscheidungen im Flussdiagramm
#let raute(mitte, b, h, fill: white, stroke: blau, dicke: 1.4pt) = {
  let (x, y) = mitte
  draw.line(
    (x - b / 2, y),
    (x, y + h / 2),
    (x + b / 2, y),
    (x, y - h / 2),
    close: true,
    fill: fill,
    stroke: kontur(stroke, dicke: dicke),
  )
}

// Kreis mit Zahl
#let kreis-zahl(mitte, zahl, farbe: blau, radius: 0.55, size: 19pt) = {
  draw.circle(mitte, radius: radius, fill: farbe, stroke: none)
  t(mitte, text(fill: white, weight: "bold")[#zahl], size: size)
}
