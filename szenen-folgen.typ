#import "inhalt.typ": *
#import "bausteine.typ": *
#import "@preview/lilaq:0.6.0" as lq

#let gruen-dunkel = gruen.darken(20%)

// ---------------------------------------------------------------- Ablauf des Vortrags
#let szene-ablauf(s) = szene({
  let spalten = (
    ([Grundlagen], ([RSA], [SSL-v3-Handshake], [PKCS \#1 Padding])),
    ([Angriff], ([Angriffsidee], [Ablauf der Suche], [Ergebnis, Aufwand])),
    ([Folgen], ([DROWN], [Aktuelles Risiko], [Gegenmaßnahmen])),
    ([Fazit], ([Zusammenfassung],)),
  )
  let x(i) = 0.2 + i * 6.5
  draw.line((x(0) + 0.7, 10.6), (x(3) + 0.7, 10.6), stroke: kontur(blau, dicke: 2pt))
  for (i, (titel, punkte)) in spalten.enumerate() {
    kreis-zahl((x(i) + 0.7, 10.6), [#(i + 1)], radius: 0.7, size: 24pt)
    t((x(i), 8.8), titel, size: 26pt, weight: "bold", anchor: "west", ausrichtung: left)
    for (k, p) in punkte.enumerate() {
      t((x(i), 7.2 - k * 1.2), [#sym.bullet #h(0.35em) #p], size: 18pt, anchor: "west", ausrichtung: left)
    }
  }
  kachel((0.2, 0.3), (25.8, 3.3), fill: blau-hell, stroke: blau)
  t(
    (13, 1.8),
    [*Ziel des Angriffs:* eine mit RSA verschlüsselte Nachricht \ entschlüsseln, ohne den privaten Schlüssel zu kennen],
    size: 24pt,
  )
})

// ---------------------------------------------------------------- DROWN
#let szene-drown(s) = szene({
  let alt = if s >= 2 { rot } else { geist }

  // Opfer
  kachel((0, 6.9), (5.4, 10.1), fill: white)
  t((2.7, 9.1), [Opfer], size: 21pt, weight: "bold")
  t((2.7, 7.9), [Browser], size: 15pt, fill: grau)

  // Server mit zwei Diensten, die denselben Schlüssel nutzen
  kachel((12.4, 0.3), (26, 11.8), fill: white)
  t((19.2, 10.9), [Server], size: 21pt, weight: "bold")
  kachel((13.0, 7.2), (18.4, 9.6), fill: blau-hell, stroke: blau)
  t((15.7, 8.65), [TLS 1.2], size: 19pt, weight: "bold")
  t((15.7, 7.8), [modern], size: 15pt, fill: grau)
  kachel((13.0, 3.0), (18.4, 5.4), fill: white, stroke: alt)
  t((15.7, 4.45), [SSL v2], size: 19pt, weight: "bold", fill: alt)
  t((15.7, 3.6), [veraltet], size: 15pt, fill: alt)
  kachel((20.2, 3.0), (25.4, 9.6), fill: blau-hell, stroke: blau)
  t((22.8, 7.5), [dasselbe \ RSA-Schlüsselpaar], size: 15pt)
  t((22.8, 4.6), $(n, e, d)$, size: 19pt)
  draw.line((18.4, 8.4), (20.2, 8.4), stroke: kontur(blau, dicke: 1.6pt))
  draw.line((18.4, 4.2), (20.2, 4.2), stroke: kontur(alt, dicke: 1.6pt))

  // Die moderne Verbindung
  pfeil((5.7, 8.4), (12.8, 8.4), farbe: gruen)
  t((9.2, 9.25), [moderne \ TLS-Verbindung], size: 15pt, fill: grau)
  t((9.2, 7.6), $#vc = #vm^e mod n$, size: 18pt)

  if s >= 1 {
    pfeil((6.9, 8.4), (6.9, 5.95), gestrichelt: true)
    t((7.2, 6.55), [fängt #vc ab], size: 15pt, fill: grau, anchor: "west")
  }
  // Der Angreifer: Im letzten Schritt wird nur der Rand grün. Eine Füllung, die die Farbe wechselt,
  // läge beim Morph kurz über dem Text der Kachel.
  if s >= 1 {
    kachel((0, 0.2), (8.4, 5.6), fill: none, stroke: if s >= 3 { gruen } else { blau })
    t((4.2, 4.85), [Angreifer], size: 21pt, weight: "bold")
    t((4.2, 4.15), [kennt #vc], size: 15pt, fill: grau)
  }
  if s >= 2 {
    pfeil((8.7, 4.9), (12.8, 4.9), farbe: rot)
    t((10.75, 5.55), [Anfragen #vcp], size: 15pt, fill: rot)
    pfeil((12.8, 3.6), (8.7, 3.6), farbe: rot)
    t((10.75, 2.95), [_ja_ / _nein_], size: 15pt, fill: rot)
    t((4.2, 3.15), [Bleichenbacher-Angriff \ über SSL v2], size: 15pt, fill: grau)
  }
  if s >= 3 {
    t((4.2, 1.35), [erhält #vm und liest \ die TLS-Verbindung mit], size: 16pt, weight: "bold", fill: gruen-dunkel)
  }
})

// ---------------------------------------------------------------- Aktuelles Risiko
#let szene-risiko(s) = szene({
  let daten = (
    ([SSL v2], 146, 0),
    ([SSL v3], 1736, 0),
    ([TLS 1.0], 33289, 1),
    ([TLS 1.1], 35777, 1),
    ([TLS 1.2], 133987, 2),
    ([TLS 1.3], 96280, 2),
  )
  let farben = (rot, orange, gruen)
  let gesamt = 150000
  let breite = 8.4
  let x0 = 3.5
  let zeile(i) = 10.1 - 1.65 * i
  let tausend(zahl) = {
    let ziffern = str(zahl).clusters()
    let n = ziffern.len()
    ziffern.enumerate().map(((k, z)) => if k > 0 and calc.rem(n - k, 3) == 0 { "\u{202F}" + z } else { z }).join()
  }

  t((0.3, 11.65), [Top 150 000 Websites, Stand 11/2024 (SSL Pulse)], size: 16pt, fill: grau, anchor: "west")
  // Die Datenfläche deckt sich mit den CeTZ-Koordinaten: x0 bis x0 + breite, Zeilen bei zeile(i).
  let mindestlaenge = 0.06 / breite * gesamt
  // Schritt 0: Balken bei null, Schritt 1: Balken wachsen, ab Schritt 2 werden die Gruppen eingefärbt.
  let laenge(anzahl) = if s >= 1 { calc.max(anzahl, mindestlaenge) } else { mindestlaenge }
  draw.content((x0, zeile(0) + 1.65 / 2), anchor: "north-west", {
    lq.diagram(
      width: breite * 1cm,
      height: 6 * 1.65cm,
      margin: 0%,
      bounds: "data-area",
      xlim: (0, gesamt),
      ylim: (5.5, -0.5),
      xaxis: (hidden: true),
      yaxis: (hidden: true),
      grid: none,
      lq.hbar(
        daten.map(((_, anzahl, _)) => laenge(anzahl)),
        range(daten.len()),
        width: 1 / 1.65,
        fill: daten.map(((_, _, gruppe)) => if s > gruppe + 1 { farben.at(gruppe) } else { blau-mittel }),
      ),
      ..daten
        .enumerate()
        .map(((i, (name, anzahl, _))) => {
          let prozent = calc.round(anzahl / gesamt * 100, digits: if anzahl < 5000 { 1 } else { 0 })
          (
            lq.place(0, i, align: right, pad(right: 0.3cm, text(size: 21pt, weight: "bold", name))),
            lq.place(laenge(anzahl), i, align: left, pad(left: 0.3cm, text(size: 17pt, fill: if s >= 1 { blau } else {
              white
            })[
              #tausend(anzahl) #text(fill: if s >= 1 { grau } else { white })[(#str(prozent).replace(".", ",") %)]
            ])),
          )
        })
        .flatten(),
    )
  })

  let gruppen = (
    (0, 1, [*unsicher* \ Bleichenbacher \ DROWN, POODLE]),
    (2, 3, [*veraltet* \ seit 2021 abgekündigt]),
    (4, 5, [*aktuell* \ RSA-Schlüsselaustausch \ nur noch in TLS 1.2]),
  )
  for (g, (von, bis, beschreibung)) in gruppen.enumerate() {
    if s > g + 1 {
      let f = if g == 2 { gruen-dunkel } else { farben.at(g) }
      decorations.brace((16.6, zeile(von) + 0.55), (16.6, zeile(bis) - 0.55), amplitude: 0.3, stroke: kontur(
        f,
        dicke: 1.8pt,
      ))
      t((17.3, (zeile(von) + zeile(bis)) / 2), beschreibung, size: 18pt, fill: f, anchor: "west", ausrichtung: left)
    }
  }
})

// ---------------------------------------------------------------- Gegenmaßnahmen
#let szene-gegenmassnahmen(s) = szene({
  let spalte(i) = 0.1 + i * 8.4
  let kopf(i, nr, titel, unterzeile) = {
    let x = spalte(i)
    kreis-zahl((x + 0.5, 10.9), [#nr], radius: 0.5, size: 19pt)
    t((x + 1.3, 11.1), titel, size: 20pt, weight: "bold", anchor: "west")
    t((x + 1.3, 10.35), unterzeile, size: 15pt, fill: grau, anchor: "west")
  }
  let beschreibung(mitte, body) = t((mitte, 2.3), body, size: 18pt)

  // 1. Einheitliche Fehlermeldungen
  let x = spalte(0)
  kopf(0, 1, [Einheitliche Fehler], [PKCS \#1 v2.0])
  pfeil((x, 8.3), (x + 1.2, 7.7), farbe: gruen)
  pfeil((x, 5.5), (x + 1.2, 6.1), farbe: orange)
  t((x + 0.6, 8.95), [gültig], size: 15pt, fill: gruen-dunkel)
  t((x + 0.75, 4.75), [ungültig], size: 15pt, fill: orange)
  kachel((x + 1.3, 5.2), (x + 3.7, 8.6), fill: blau-hell, stroke: blau)
  t((x + 2.5, 6.9), [Server], size: 17pt, weight: "bold")
  pfeil((x + 3.7, 6.9), (x + 4.3, 6.9), farbe: blau)
  t((x + 4.5, 6.9), [decryption \ error], size: 16pt, weight: "bold", anchor: "west", ausrichtung: left)
  beschreibung(x + 3.9, [Immer dieselbe Antwort. \ Das Orakel liefert \ keine Information mehr.])

  // 2. OAEP
  if s >= 1 {
    let x = spalte(1)
    kopf(1, 2, [OAEP], [PKCS \#1 v2.0])
    t((x, 9.3), [v1.5: festes Format], size: 15pt, fill: grau, anchor: "west")
    zelle(x, 7.9, 1.0, 1.1, mono[00], fill: gruen-hell, rand: gruen, size: 17pt)
    zelle(x + 1.0, 7.9, 1.0, 1.1, mono[02], fill: gruen-hell, rand: gruen, size: 17pt)
    zelle(x + 2.0, 7.9, 2.8, 1.1, [Zufall], rand: blau, size: 15pt)
    zelle(x + 4.8, 7.9, 1.0, 1.1, mono[00], size: 17pt)
    zelle(x + 5.8, 7.9, 1.9, 1.1, vm, size: 17pt, farbe: rot)
    t((x, 6.5), [OAEP: kein erkennbarer Kopf], size: 15pt, fill: grau, anchor: "west")
    zelle(x, 5.1, 1.0, 1.1, mono[00], size: 17pt)
    zelle(x + 1.0, 5.1, 2.2, 1.1, [Seed], fill: orange-hell, rand: orange, size: 15pt)
    zelle(x + 3.2, 5.1, 4.5, 1.1, [maskierte Daten], size: 14pt)
    beschreibung(x + 3.85, [Seed und Maske zufällig: \ Der Block hat keinen \ festen Anfang mehr.])
  }

  // 3. ECDHE
  if s >= 2 {
    let x = spalte(2)
    kopf(2, 3, [ECDHE, TLS 1.3], [statt RSA])
    kachel((x, 6.4), (x + 2.3, 9.0), fill: blau-hell, stroke: blau)
    t((x + 1.15, 7.7), [Client], size: 16pt, weight: "bold")
    kachel((x + 6.5, 6.4), (x + 8.8, 9.0), fill: blau-hell, stroke: blau)
    t((x + 7.65, 7.7), [Server], size: 16pt, weight: "bold")
    pfeil((x + 2.5, 8.3), (x + 6.3, 8.3), farbe: gruen)
    pfeil((x + 6.3, 6.9), (x + 2.5, 6.9), farbe: gruen)
    t((x + 4.4, 8.8), [öffentlicher Wert], size: 14pt, fill: grau)
    t((x + 4.4, 6.4), [öffentlicher Wert], size: 14pt, fill: grau)
    draw.line((x + 1.15, 6.2), (x + 1.15, 5.6), (x + 7.65, 5.6), (x + 7.65, 6.2), stroke: kontur(
      gruen,
      dicke: 1.6pt,
      gestrichelt: true,
    ))
    t((x + 4.4, 4.65), [beide berechnen daraus \ denselben Schlüssel], size: 15pt, fill: grau)
    beschreibung(x + 4.4, [Der Schlüssel wird nicht \ mehr RSA-verschlüsselt \ übertragen.])
  }
})

// ---------------------------------------------------------------- Fazit
#let szene-fazit(s) = szene({
  // Im ersten Schritt steht die Kette tiefer. Mit den Gegenmaßnahmen rückt sie nach oben.
  let dy = if s == 0 { -2.6 } else { -1.2 }
  let x(i) = 0.7 + i * 6.5
  let kasten(i, titel, unten) = {
    kachel((x(i), 7.0 + dy), (x(i) + 5.1, 10.8 + dy), fill: blau-hell, stroke: blau)
    t((x(i) + 2.55, 9.85 + dy), titel, size: 17pt, weight: "bold")
    t((x(i) + 2.55, 8.0 + dy), unten, size: 15pt, fill: grau)
    if i < 3 { pfeil((x(i) + 5.2, 8.9 + dy), (x(i) + 6.4, 8.9 + dy), farbe: blau) }
  }
  t((0.7, 11.6 + dy), [Angriff in Kurzform], size: 17pt, fill: grau, anchor: "west")
  kasten(0, [Festes Format], [Block beginnt \ mit #mono[00 02]])
  kasten(1, [Antwort des \ Servers], [_ja_ oder _nein_: \ ein Bit])
  kasten(2, [Intervall \ halbiert sich], [pro Runde \ ein Bit])
  kasten(3, [Klartext #vm], [nach etwa so vielen \ Runden wie Bits])

  if s >= 1 {
    let schutz(i, titel, unten) = {
      let xc = x(i) + 2.55
      pfeil((xc, 4.6), (xc, 5.7), farbe: gruen)
      kachel((xc - 3.05, 2.2), (xc + 3.05, 4.4), fill: gruen-hell, stroke: gruen)
      t((xc, 3.65), titel, size: 16pt, weight: "bold", fill: gruen-dunkel)
      t((xc, 2.85), unten, size: 15pt, fill: grau)
    }
    t((x(2) + 2.55, 3.3), [Gegenmaßnahmen], size: 17pt, weight: "bold", fill: gruen-dunkel)
    schutz(0, [OAEP], [kein festes Format])
    schutz(1, [Einheitliche Fehler], [immer gleiche Antwort])
    schutz(3, [ECDHE, TLS 1.3], [Austausch ohne RSA])
  }
})

// ---------------------------------------------------------------- Quellen
#let szene-quellen(s) = szene({
  let eintraege = (
    [Daniel Bleichenbacher: _Chosen Ciphertext Attacks Against Protocols Based on the RSA Encryption Standard PKCS \#1._ CRYPTO ’98, 1998.],
    [Nimrod Aviram et al.: _DROWN: Breaking TLS using SSLv2._ USENIX Security Symposium, 2016.],
    [RFC 8017: _PKCS \#1: RSA Cryptography Specifications Version 2.2._ 2016. \ RFC 3218: _Preventing the Million Message Attack on Cryptographic Message Syntax._ 2002.],
    [RFC 6101: _The Secure Sockets Layer (SSL) Protocol Version 3.0._ 2011.],
    [Qualys SSL Labs: _SSL Pulse._ https://www.ssllabs.com/ssl-pulse/ (Stand 11/2024, abgerufen am 29.05.2025)],
    [Seminararbeit und Implementierung: Lennard Sonntag und Silas Meyer, Ostfalia Hochschule.],
    [Titelbild: KI-generiert.],
  )
  let zeilen = eintraege.enumerate().map(((i, e)) => (text(fill: grau)[#(i + 1)], e)).flatten()
  t(
    (0.3, 11.7),
    box(width: 25.4cm, grid(columns: (1.1cm, 1fr), row-gutter: 0.5cm, ..zeilen)),
    size: 16pt,
    anchor: "north-west",
    ausrichtung: left,
  )
})
