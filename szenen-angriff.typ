#import "inhalt.typ": *
#import "bausteine.typ": *
#import "@preview/lilaq:0.6.0" as lq

// ---------------------------------------------------------------- Angriffsidee
#let szene-angriffsidee(s) = szene({
  // Opfer
  kachel((0, 7.4), (6.4, 11.8), fill: white)
  t((3.2, 10.8), [Opfer], size: 21pt, weight: "bold")
  t((3.2, 9.0), [sendet das Pre-Master \ Secret #vm], size: 15pt, fill: grau)

  // Server
  kachel((14.4, 0.3), (26, 11.8), fill: white)
  t((20.2, 10.8), [Server], size: 21pt, weight: "bold")
  t((20.2, 9.75), [besitzt den privaten Schlüssel $d$], size: 15pt, fill: grau)

  // Das verschlüsselte Pre-Master Secret
  pfeil((6.7, 9.6), (14.1, 9.6), farbe: gruen)
  t((10.4, 10.55), $#vc = #vm^e mod n$, size: 20pt)
  t((10.4, 8.75), [mit dem öffentlichen \ Schlüssel verschlüsselt], size: 15pt, fill: grau)

  if s >= 1 {
    kachel((0, 0.3), (8.6, 6.0), fill: white)
    t((4.3, 5.2), [Angreifer], size: 21pt, weight: "bold")
    pfeil((7.5, 9.6), (7.5, 6.3), gestrichelt: true)
    t((7.9, 7.1), [belauscht die \ Verbindung], size: 15pt, fill: grau, anchor: "west")
    t((4.3, 4.2), [kennt $(n, e)$ und #vc], size: 15pt, fill: grau)
  }
  if s >= 2 {
    t((4.3, 3.35), [wählt #vs und berechnet], size: 15pt, fill: grau)
    t((4.3, 2.45), $#vcp = #vc dot #vs^e mod n$, size: 21pt)
    pfeil((8.9, 2.45), (14.1, 2.45), farbe: gruen)
    t((11.5, 3.15), vcp, size: 21pt)
  }
  // Der Kasten erscheint zusammen mit der Prüfung, damit er beim Morph keinen Text verdeckt.
  if s >= 3 {
    kachel((14.9, 0.7), (25.5, 5.9), fill: gruen-hell, stroke: gruen)
  }
  if s >= 4 {
    t((25.2, 5.4), [Orakel], size: 17pt, weight: "bold", fill: gruen.darken(20%), anchor: "east")
    t((20.2, 2.3), [Antwort: _ja_ oder _nein_], size: 21pt, weight: "bold")
    t((20.2, 1.3), [ein Bit Information pro Anfrage], size: 17pt, fill: grau)
    pfeil((14.4, 1.0), (8.9, 1.0), farbe: blau)
    t((11.65, 1.75), [_ja_ / _nein_], size: 17pt)
  }
  if s >= 3 {
    t((20.2, 8.1), [entschlüsselt], size: 15pt, fill: grau)
    t((20.2, 7.1), $#vmp = #vcp^d mod n$, size: 22pt)
    t((20.2, 5.3), [prüft], size: 15pt, fill: grau)
    t((20.2, 4.3), [Beginnt $#vmp$ mit #text(weight: "bold", mono[00 02])?], size: 21pt)
  }
})

// ---------------------------------------------------------------- Orakel mit einem Bit: Parität
#let szene-paritaet(s) = szene({
  let bereiche = ((0, 14), (0, 7), (4, 7), (4, 5), (4, 4))
  let (von, bis) = bereiche.at(s)
  let x0 = 1.0
  let w = 1.6

  t(
    (x0, 11.6),
    [Orakel: Der Server antwortet, ob $#vs dot #vm thin mod thin n$ gerade ist.],
    size: 17pt,
    fill: grau,
    anchor: "west",
  )
  t((x0, 10.75), [Mögliche Werte für #vm bei $n = 15$], size: 17pt, fill: grau, anchor: "west")
  for i in range(15) {
    let drin = i >= von and i <= bis
    let gefunden = s == 4 and i == 4
    zelle(
      x0 + i * w,
      8.8,
      w,
      1.5,
      [#i],
      fill: if gefunden { rot-hell } else if drin { gruen-hell } else { white },
      rand: if gefunden { rot } else if drin { blau } else { grau-linie },
      farbe: if gefunden { rot } else if drin { blau } else { grau-linie },
      size: 22pt,
    )
  }

  // Kopfzeile der Tabelle
  let spalten = (1.0, 4.6, 14.0, 19.0)
  for (x, titel) in spalten.zip(([Anfrage], [Der Server rechnet], [Antwort], [Der Angreifer weiß dann])) {
    t((x, 7.85), titel, size: 16pt, fill: grau, anchor: "west")
  }
  draw.line((1.0, 7.4), (25.0, 7.4), stroke: kontur(grau-linie, dicke: 1pt))

  let m4 = text(fill: rot, $4$)
  let zeilen = (
    ($#vs = 2$, $2 dot #m4 thin mod thin 15 = 8$, [gerade], $#vm in [0, 7]$),
    ($#vs = 4$, $4 dot #m4 thin mod thin 15 = 1$, [ungerade], $#vm in [4, 7]$),
    ($#vs = 8$, $8 dot #m4 thin mod thin 15 = 2$, [gerade], $#vm in [4, 5]$),
    ($#vs = 16$, $16 dot #m4 thin mod thin 15 = 4$, [gerade], $#vm = 4$),
  )
  for (k, zeile) in zeilen.enumerate() {
    if s >= k + 1 {
      let y = 6.4 - 1.4 * k
      for (x, inhalt) in spalten.zip(zeile) {
        t((x, y), inhalt, size: 22pt, anchor: "west")
      }
    }
  }
})

// ---------------------------------------------------------------- Zahlenraum: B, 2B und 3B − 1
#let szene-zahlenraum(s) = szene({
  let x0 = 4.4
  let w = 2.2
  let h = 1.6
  let zeile(y, name, kopf, rest, fill, rand, kommentar) = {
    t((x0 - 0.5, y + h / 2), name, size: 27pt, anchor: "east")
    let inhalt = (kopf.at(0), kopf.at(1), rest, [$dots$], rest)
    for (i, z) in inhalt.enumerate() {
      let kopfzelle = i < 2
      let x = x0 + i * w
      zelle(
        x,
        y,
        w,
        h,
        if i == 3 { z } else { mono(z) },
        fill: if kopfzelle { fill } else { white },
        rand: if i == 3 { white } else if kopfzelle { rand } else { blau },
        farbe: if i == 3 { grau } else { blau },
        size: 24pt,
      )
      if i == 3 {
        draw.line((x, y), (x + w, y), stroke: kontur(blau, dicke: 1.3pt, gestrichelt: true))
        draw.line((x, y + h), (x + w, y + h), stroke: kontur(blau, dicke: 1.3pt, gestrichelt: true))
      }
    }
    t((x0 + 5 * w + 0.6, y + h / 2), kommentar, size: 19pt, anchor: "west", ausrichtung: left)
  }

  zeile(9.9, $B$, ([00], [01]), [00], grau-hell, blau-mittel, $B = 2^(8(k - 2))$)
  if s >= 1 {
    zeile(7.7, $2B$, ([00], [02]), [00], gruen-hell, gruen, [kleinster Block \ mit Kopf #mono[00 02]])
  }
  if s >= 2 {
    zeile(5.5, $3B - 1$, ([00], [02]), [FF], gruen-hell, gruen, [größter Block \ mit Kopf #mono[00 02]])
    t((13, 4.2), [Jeder Block mit Kopf #mono[00 02] liegt zwischen $2B$ und $3B - 1$.], size: 22pt)
  }
  if s >= 3 {
    let y = 1.7
    draw.line((1, y), (25, y), stroke: kontur(blau, dicke: 2.2pt))
    draw.circle((1, y), radius: 0.14, fill: blau, stroke: none)
    draw.circle((25, y), radius: 0.14, fill: blau, stroke: none)
    draw.rect((4.5, y - 0.22), (8.5, y + 0.22), fill: gruen, stroke: none)
    draw.circle((6.2, y), radius: 0.22, fill: rot, stroke: none)
    t((1, y - 0.8), [$0$], size: 20pt)
    t((4.5, y - 0.8), [$2B$], size: 20pt)
    t((8.5, y - 0.8), [$3B - 1$], size: 20pt)
    t((25, y - 0.8), [$n$], size: 20pt)
    t((6.2, y - 0.8), vm, size: 20pt)
    t((6.5, y + 1.0), [$M_0$], size: 24pt, fill: gruen.darken(20%))
    t((25, y + 1.0), [Anfangsintervall: #vm liegt in $M_0$.], size: 21pt, anchor: "east")
  }
})

// ---------------------------------------------------------------- Suche nach einem gültigen s
#let szene-suche(s) = szene({
  let y = 5.0
  let gruen-dunkel = gruen.darken(20%)

  // Zahlenstrahl wie in der Seminararbeit: Punkt, Linie, gestrichelte Lücke, Punkt
  draw.line((1, y), (20.2, y), stroke: kontur(blau, dicke: 2.2pt))
  draw.line((20.2, y), (22.4, y), stroke: kontur(blau, dicke: 2.2pt, gestrichelt: true))
  draw.line((22.4, y), (25, y), stroke: kontur(blau, dicke: 2.2pt))
  draw.circle((1, y), radius: 0.14, fill: blau, stroke: none)
  draw.circle((25, y), radius: 0.14, fill: blau, stroke: none)
  draw.rect((4.5, y - 0.22), (10.5, y + 0.22), fill: gruen, stroke: none)
  draw.circle((8.4, y), radius: 0.22, fill: rot, stroke: none)
  t((1, y - 0.8), [$0$], size: 20pt)
  t((4.5, y - 0.8), [$2B$], size: 20pt)
  t((8.4, y - 0.8), vm, size: 20pt)
  t((10.5, y - 0.8), [$3B - 1$], size: 20pt)
  t((25, y - 0.8), [$n$], size: 20pt)

  t((13, 11.2), [Gesucht: ein #vs mit $#vs dot #vm thin mod thin n in [2B, 3B - 1]$], size: 22pt)
  if s >= 1 {
    bogen(8.4, 15.8, y, 2.4, farbe: grau, dicke: 2.2pt, gestrichelt: "dotted")
    bogen(15.8, 23.2, y, 2.4, farbe: grau, dicke: 2.2pt, gestrichelt: "dotted")
    t((12.1, y + 2.95), [$+ #vm$], size: 19pt, fill: grau)
    t((19.5, y + 2.95), [$+ #vm$], size: 19pt, fill: grau)
    t((15.8, y - 1.6), [$2 #vm$], size: 19pt, fill: grau)
    t((23.2, y - 1.6), [$3 #vm$], size: 19pt, fill: grau)
    t((13, 10.1), [Erhöht man #vs um 1, wächst $#vs dot #vm$ um #vm.], size: 20pt)
  }
  if s >= 2 {
    bogen(23.2, 30.6, y, 2.4, farbe: gruen, dicke: 2.6pt, ende: 25, links: 1)
    t((6.6, y - 1.9), [$4 #vm - n$ \ #text(fill: gruen-dunkel, weight: "bold")[Orakel: _ja_]], size: 19pt)
    t((13, 9.0), [Hinter $n$ geht es bei $0$ weiter. Im Fenster antwortet der Server mit _ja_.], size: 20pt)
  }
  if s >= 3 {
    t((13, 1.5), [$#vm dot #vs - #vr dot n in [2B, 3B - 1]$ mit $#vs = 4$ und $#vr = 1$ Umlauf], size: 21pt)
    t(
      (13, 0.45),
      [Start bei $#vs1 = ceil(n / (3B))$: Für kleinere #vs gibt es noch keinen Umlauf um $n$.],
      size: 18pt,
      fill: grau,
    )
  }
})

// ---------------------------------------------------------------- Intervall eingrenzen
// Alle Formeln sind gleich groß. Im nächsten Schritt wandern die Symbole der aktuellen Formel in die
// neue Formel darunter, und an ihrer Stelle blendet eine Kopie ein. Die Kopie ist um 0,4 % größer
// und hat damit andere Glyphenformen, deshalb paart der Morph die Symbole mit der neuen Formel.
#let szene-intervall(s) = szene({
  let x = 0.5
  let oben(y) = 12 - y
  let titel(y, body) = t((x, oben(y)), body, size: 17pt, fill: grau, anchor: "west")
  let formel(y, schritt, body) = t(
    (x, oben(y)),
    body,
    size: if s == schritt { 23pt } else { 23pt * 1.004 },
    anchor: "west",
  )

  titel(0.4, [Der Server antwortet mit _ja_, wenn $#vm dot #vsi$ nach #vr Umläufen um $n$ im Fenster liegt:])
  formel(1.35, 0, $2B <= #vm dot #vsi - #vr dot n <= 3B - 1$)
  if s >= 1 {
    titel(2.6, [Nach #vr umgestellt, mit #vm aus $[a, b] = M_(i-1)$: mögliche Umläufe])
    formel(4.2, 1, $display((a #vsi - 3B + 1) / n <= #vr <= (b #vsi - 2B) / n)$)
  }
  if s >= 2 {
    titel(5.85, [Nach #vm umgestellt: ein Intervall für jedes mögliche #vr])
    formel(7.45, 2, $display((2B + #vr n) / #vsi <= #vm <= (3B - 1 + #vr n) / #vsi)$)
  }
  if s >= 3 {
    titel(9.05, [Das neue $M_i$ besteht aus allen diesen Intervallen, geschnitten mit $[a, b]$:])
    formel(
      10.85,
      3,
      $M_i <- union [max(a, ceil(display((2B + #vr n) / #vsi))), min(b, floor(display((3B - 1 + #vr n) / #vsi)))]$,
    )
  }
})

// ---------------------------------------------------------------- Intervall eingrenzen mit n = 1000
// Eine Runde der Rechnung als eigener kleiner Canvas. Er wird mit place neben die Szene gesetzt,
// damit er auch links außerhalb des Bildes liegen kann, ohne die Szene zu verschieben.
// Jede Runde hat einen minimal anderen Schriftgrad f. So paart der Morph Glyphen nur innerhalb
// derselben Runde, und keine Ziffer oder Klammer springt in einen anderen Block.
#let rechenblock(d, f) = canvas(length: 1cm, {
  let gruen-dunkel = gruen.darken(20%)
  draw.rect((0, 0), (12.5, 7.3), stroke: none)
  t((0, 6.6), [Der Server antwortet _ja_ für #vs $= #d.s$], size: 21pt * f, weight: "bold", anchor: "west")
  t((0, 5.35), $#d.rmin <= 1000 #vr <= #d.rmax ==> #vr = #d.r$, size: 22pt * f, anchor: "west")
  t(
    (0, 3.8),
    $ceil(display(#d.zu / #d.s)) = #d.u " und " floor(display(#d.zo / #d.s)) = #d.o$,
    size: 21pt * f,
    anchor: "west",
  )
  t((0, 2.25), $#d.name = \[max(#d.a, #d.u), min(#d.b, #d.o)\]$, size: 21pt * f, anchor: "west")
  t((0, 0.95), $= \[#d.u, #d.o\]$, size: 26pt * f, anchor: "west", weight: "bold", fill: gruen-dunkel)
})

// Rundenwerte nach dem Algorithmus: Runde 1 ist die erste Suche (Schritt 2.a), danach bleibt nur ein
// Intervall, und jede weitere Runde ist die optimierte Suche (Schritt 2.c).
#let runden = (
  (s: 5, rmin: 701, rmax: 1295, r: 1, zu: 1200, zo: 1299, u: 240, o: 259, a: 200, b: 299, name: $M_1$),
  (s: 13, rmin: 2821, rmax: 3167, r: 3, zu: 3200, zo: 3299, u: 247, o: 253, a: 240, b: 259, name: $M_2$),
  (s: 29, rmin: 6864, rmax: 7137, r: 7, zu: 7200, zo: 7299, u: 249, o: 251, a: 247, b: 253, name: $M_3$),
  (s: 61, rmin: 14890, rmax: 15111, r: 15, zu: 15200, zo: 15299, u: 250, o: 250, a: 249, b: 251, name: $M_4$),
)

// Balken mit dem aktuellen Intervall. Die Beschriftung wechselt per Überblendung: Ihre Schriftgröße
// springt zwischen zwei fast gleichen Werten, sodass der Morph die Ziffern nicht paart und sie
// nicht durcheinanderwirbeln.
#let szene-rechenbalken(s) = szene({
  let px(v) = 1 + (v - 200) * 0.24
  let intervalle = ((200, 299), (240, 259), (247, 253), (249, 251), (250, 250))
  let (a, b) = intervalle.at(s)
  let y = 9.0
  let hoehe = 1.0
  let gruen-dunkel = gruen.darken(20%)

  t((0.5, 11.55), [$n = 1000$, $B = 100$ und $M_0 = [200, 299]$], size: 17pt, fill: grau, anchor: "west")

  // Der Balken zeigt die Werte von 200 bis 300. Der grüne Teil ist das aktuelle Intervall.
  draw.rect((px(200), y), (px(300), y + hoehe), stroke: kontur(grau-linie, dicke: 1.3pt))
  draw.rect((px(a), y), (px(b + 1), y + hoehe), fill: gruen, stroke: none)
  draw.line((px(250.5), y), (px(250.5), y + hoehe + 0.25), stroke: kontur(rot, dicke: 2.6pt))
  t((px(250.5), y + hoehe + 0.8), [#vm $= 250$], size: 20pt)
  t((px(200), y - 0.5), [$200$], size: 17pt, fill: grau, anchor: "west")
  t((px(300), y - 0.5), [$300$], size: 17pt, fill: grau, anchor: "east")
  // Feste Klammerzeichen: Mitwachsende Klammern paart der Morph sonst mit denen der Rechenblöcke.
  let beschriftung = (
    $M_0 = \[200, 299\]$,
    $M_1 = \[240, 259\]$,
    $M_2 = \[247, 253\]$,
    $M_3 = \[249, 251\]$,
    $M_4 = \{\[250, 250\]\}$,
  )
  t(
    (10.2, y - 0.85),
    beschriftung.at(s),
    size: if calc.even(s) { 24pt } else { 24.4pt },
    fill: gruen-dunkel,
    anchor: "west",
  )
})

// Die letzten beiden Runden stehen nebeneinander. Eine ältere Runde fliegt links aus dem Bild.
// Ab M3 wartet die nächste Runde rechts außerhalb des Bildes und fliegt von dort ein.
#let szene-rechenbeispiel(s) = box(width: szenen-breite * 1cm, height: szenen-hoehe * 1cm, {
  szene-rechenbalken(s)
  for (k, runde) in runden.enumerate() {
    let nummer = k + 1
    let x = if s < nummer { 29.5 } else if s >= nummer + 2 { -14.5 } else if s == nummer + 1 or nummer == 1 {
      0.4
    } else { 13.3 }
    if s >= nummer or nummer >= 3 {
      place(top + left, dx: x * 1cm, dy: 4.4cm, rechenblock(runde, 1 + 0.005 * k))
    }
  }
})

// ---------------------------------------------------------------- Optimierte Suche
#let szene-optimiert(s) = szene({
  let x = 0.5

  t(
    (x, 11.5),
    [Nur noch ein Intervall $[a, b]$: Erst #vri wählen, dann #vsi dazu suchen.],
    size: 19pt,
    fill: grau,
    anchor: "west",
  )
  t((x, 9.85), $#vri >= 2 dot display((b #vsi1 - 2B) / n)$, size: 26pt, anchor: "west")
  t((x + 12.5, 9.85), [Startwert: halbiert das Intervall], size: 16pt, fill: grau, anchor: "west")
  if s >= 1 {
    t((x, 7.6), $display((2B + #vri n) / b) <= #vsi < display((3B + #vri n) / a)$, size: 26pt, anchor: "west")
    t((x + 12.5, 7.6), [Bereich für #vsi bei diesem #vri], size: 16pt, fill: grau, anchor: "west")
  }

  // Schleife aus Kästen
  // Kasten und Inhalt wechseln die Farbe gemeinsam, auch die Variablen. Sonst läge die Füllung
  // beim Morph kurz über ihnen.
  let kasten(x0, x1, ab, inhalt) = {
    let an = s >= ab
    let v(farbe, body) = text(fill: if an { farbe } else { geist }, body)
    kachel((x0, 3.4), (x1, 5.2), fill: if an { blau-hell } else { white }, stroke: if an { blau } else { geist })
    t(((x0 + x1) / 2, 4.3), inhalt(v), size: 17pt, fill: if an { blau } else { geist })
  }
  kasten(0.2, 4.4, 0, v => [#v(hellblau, $r_i$) wählen])
  kasten(5.8, 10.0, 1, v => [#v(orange, $s_i$) im Bereich \ suchen])
  kasten(11.4, 15.6, 2, v => [Anfrage $#v(gruen, $c$) dot #v(orange, $s_i$)^e$ \ senden])
  kasten(22.2, 25.8, 2, v => [Intervall \ eingrenzen])
  let ab2 = if s >= 2 { blau } else { geist }
  pfeil((4.4, 4.3), (5.8, 4.3), farbe: if s >= 1 { blau } else { geist })
  pfeil((10.0, 4.3), (11.4, 4.3), farbe: ab2)
  pfeil((15.6, 4.3), (17.0, 4.3), farbe: ab2)
  raute((18.8, 4.3), 3.6, 2.4, stroke: ab2)
  t((18.8, 4.3), [_ja_?], size: 19pt, fill: ab2)
  pfeil((20.6, 4.3), (22.2, 4.3), farbe: ab2)
  t((21.4, 4.8), [_ja_], size: 15pt, fill: ab2)
  draw.line((18.8, 3.1), (18.8, 1.3), (2.3, 1.3), (2.3, 3.4), stroke: kontur(ab2, dicke: 1.8pt), mark: (
    end: "stealth",
    fill: ab2,
    scale: 0.9,
  ))
  t((10.5, 0.7), [nein: #vri erhöhen und weitersuchen], size: 17pt, fill: ab2)
})

// ---------------------------------------------------------------- Ablauf des Angriffs (Flussdiagramm)
// Schritt 4 zeigt das ganze Diagramm. Davor ist geist, was noch nicht dran war, blau der aktuelle Abschnitt, grau der vorherige.
#let szene-ablauf-angriff(s) = szene({
  let fk(stufe) = if s == 4 { blau } else if s < stufe { geist } else if s == stufe { blau } else { grau }
  let y = 6.0

  let kasten(mitte, breite, stufe, nr, name) = {
    let f = fk(stufe)
    kachel((mitte - breite / 2, y - 0.85), (mitte + breite / 2, y + 0.85), fill: white, stroke: f, radius: 0.25)
    t((mitte, y + 0.28), nr, size: 21pt, weight: "bold", fill: f)
    t((mitte, y - 0.4), name, size: 15pt, fill: f)
  }
  let kasten-oben(mitte, breite, y0, stufe, nr, name) = {
    let f = fk(stufe)
    kachel((mitte - breite / 2, y0 - 0.85), (mitte + breite / 2, y0 + 0.85), fill: white, stroke: f, radius: 0.25)
    t((mitte, y0 + 0.28), nr, size: 21pt, weight: "bold", fill: f)
    t((mitte, y0 - 0.4), name, size: 15pt, fill: f)
  }
  let weg(stufe, ..punkte) = draw.line(..punkte, stroke: kontur(fk(stufe), dicke: 1.8pt), mark: (
    end: "stealth",
    fill: fk(stufe),
    scale: 0.9,
  ))

  // Hauptreihe
  draw.circle((0.65, y), radius: 0.32, fill: fk(0), stroke: none)
  weg(0, (1.0, y), (1.75, y))
  kasten(3.55, 3.6, 0, [2.a], [Erste Suche])
  weg(0, (5.35, y), (6.25, y))
  kasten(8.05, 3.6, 0, [3], [Eingrenzen])
  weg(1, (9.85, y), (10.75, y))
  raute((12.95, y), 4.4, 2.6, stroke: fk(1))
  t((12.95, y), [$|M| = 1$?], size: 18pt, fill: fk(1))
  weg(2, (15.15, y), (16.05, y))
  t((15.6, y + 0.5), [Ja], size: 15pt, fill: fk(2))
  raute((18.65, y), 5.2, 2.6, stroke: fk(2))
  t((18.65, y), [$M = {[a, a]}$?], size: 17pt, fill: fk(2))
  weg(3, (21.25, y), (22.15, y))
  t((21.7, y + 0.5), [Ja], size: 15pt, fill: fk(3))
  kasten(23.2, 2.2, 3, [4], [Lösung])
  weg(3, (24.3, y), (25.0, y))
  draw.circle((25.4, y), radius: 0.4, fill: white, stroke: kontur(fk(3), dicke: 1.8pt))
  draw.circle((25.4, y), radius: 0.22, fill: fk(3), stroke: none)

  // Mehrere Intervalle: Schritt 2.b, dann zurück zu Schritt 3
  weg(1, (12.95, y + 1.3), (12.95, 9.45))
  t((13.15, 8.4), [Nein #text(fill: grau)[(mehrere Intervalle)]], size: 15pt, fill: fk(1), anchor: "west")
  kasten-oben(12.95, 4.2, 10.3, 1, [2.b], [Weitersuchen])
  weg(1, (10.85, 10.3), (8.05, 10.3), (8.05, y + 0.85))

  // Ein Intervall: Schritt 2.c, dann zurück zu Schritt 3
  weg(2, (18.65, y - 1.3), (18.65, 2.55))
  t((18.85, 3.6), [Nein #text(fill: grau)[(ein Intervall)]], size: 15pt, fill: fk(2), anchor: "west")
  kasten-oben(18.65, 4.4, 1.7, 2, [2.c], [Optimierte Suche])
  weg(2, (16.45, 1.7), (8.05, 1.7), (8.05, y - 0.85))
})

// ---------------------------------------------------------------- Ergebnis und Aufwand
// Laufzeiten in Sekunden aus results.csv (gerundet, 19 bis 21 Läufe je Schlüsselgröße)
#let laufzeiten = {
  let zeilen = csv("thesis/code/results/raw.csv").slice(1)
  let groessen = (128, 256, 512, 1024, 2048, 4096)
  groessen.map(g => zeilen.filter(z => int(z.at(0)) == g).map(z => int(z.at(1).trim())))
}

#let szene-ergebnis(s) = szene({
  let gruen-dunkel = gruen.darken(20%)

  t((5.9, 10.6), [Abbruch der Suche, wenn nur noch \ ein Intervall mit einer Zahl übrig ist:], size: 17pt, fill: grau)
  t((5.9, 8.6), $|M| = 1 and M = {[a, a]}$, size: 24pt)
  t((5.9, 6.7), $==> quad #vm = a$, size: 34pt)
  t(
    (5.9, 4.7),
    [Danach wird das Padding entfernt: \ Die letzten 48 Bytes enthalten Version \ und Pre-Master Secret.],
    size: 16pt,
    fill: grau,
  )

  if s >= 1 {
    t((20, 11), [Laufzeit bis zur Lösung], size: 19pt, weight: "bold")
    // t((19.4, 0.2), [$n$ jeweils 20], size: 15pt, fill: grau)
    // Unter einer Sekunde ist die Achse linear, darüber logarithmisch (gerundete Zeiten enthalten 0).
    let zeit-ticks = (
      (0, [0]),
      (1, [1 s]),
      (10, [10 s]),
      (60, [1 min]),
      (600, [10 min]),
      (3600, [1 h]),
      (36000, [10 h]),
    )
    draw.content((19.6, 5.1), {
      set text(size: 14pt, fill: blau)
      lq.diagram(
        width: 10.2cm,
        height: 8.2cm,
        yscale: lq.scale.symlog(threshold: 1),
        ylim: (0, 40000),
        xlim: (0.4, 6.6),
        xlabel: text(size: 15pt, fill: grau)[Schlüsselgröße in Bit \ $n$ jeweils 20],
        xaxis: (ticks: ((1, [128]), (2, [256]), (3, [512]), (4, [1024]), (5, [2048]), (6, [4096])), subticks: none),
        yaxis: (ticks: zeit-ticks, subticks: none),
        grid: (stroke: grau-linie + 0.5pt),
        lq.boxplot(
          ..laufzeiten,
          fill: blau-hell,
          stroke: 1.2pt + blau,
          median: 2pt + rot,
          outliers: "o",
          outlier-size: 4pt,
          outlier-stroke: blau,
        ),
      )
    })
  }
  if s >= 2 {
    kachel((0.2, 0.2), (11.7, 3.2), fill: gruen-hell, stroke: gruen)
    t((5.95, 2.45), [Bleichenbacher schätzte bei 1024 Bit], size: 16pt, fill: grau)
    t((5.95, 1.55), [300 000 bis 2 Millionen Anfragen], size: 19pt, weight: "bold", fill: gruen-dunkel)
    t((5.95, 0.75), [die "Million Message Attack"], size: 15pt, fill: grau)
  }
})
