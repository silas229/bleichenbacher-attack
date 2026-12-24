#import "@preview/chronos:0.3.0" as chronos
#import "inhalt.typ": *
#import "bausteine.typ": *

// ---------------------------------------------------------------- SSL v3: Handshake
// Die Szene ist höher als die Folie. Der Viewport läuft mit dem Handshake nach unten.
#let hs-hoehe = 19.0
#let hs-diagramm-oben = 3.6

// Höhe der Pfeile von oben, je Nachricht (5 ist die Schleife für das Master Secret)
#let hs-zeilen = (6.4, 8.02, 9.65, 11.28, 13.6, 16.0, 17.64, 18.55)

#let hs-farbe(s, nr, angriff: false) = {
  if angriff and s >= nr {
    rot
  } else if nr == 6 and s == 7 {
    blau
  } else if s == nr {
    blau
  } else if s > nr {
    grau
  } else {
    geist
  }
}

#let hs-nachricht(s, nr, von, nach, name, angriff: false) = {
  let farbe = hs-farbe(s, nr, angriff: angriff)
  chronos._seq(von, nach, color: farbe, comment: text(fill: farbe, weight: "bold", size: 8.5pt)[#name])
}

#let hs-schleife(s, p, links: false) = {
  let farbe = hs-farbe(s, 5)
  chronos._seq(
    p,
    p,
    color: farbe,
    flip: links,
    comment-align: if links { "right" } else { "left" },
    comment: text(fill: farbe)[#text(weight: "bold", size: 8.5pt)[Master Secret] \ #text(size: 6.8pt)[berechnen]],
  )
}

#let hs-diagramm(s) = {
  set text(size: 8pt)
  chronos.diagram(
    (
      ..chronos._par("C", display-name: text(weight: "bold")[Client], color: blau-hell, show-bottom: false),
      ..chronos._par("S", display-name: text(weight: "bold")[Server], color: blau-hell, show-bottom: false),
      ..chronos._col("C", "S", min-width: 140),
      ..hs-nachricht(s, 1, "C", "S", [ClientHello]),
      ..hs-nachricht(s, 2, "S", "C", [ServerHello]),
      ..hs-nachricht(s, 3, "S", "C", [Certificate]),
      ..hs-nachricht(s, 4, "C", "S", [ClientKeyExchange], angriff: true),
      ..chronos._sync((..hs-schleife(s, "C"), ..hs-schleife(s, "S", links: true))),
      ..hs-nachricht(s, 6, "C", "S", [ClientFinished]),
      ..hs-nachricht(s, 6, "S", "C", [ServerFinished]),
    ),
    width: 12.5cm,
  )
}

#let szene-handshake(s) = szene(hoehe: hs-hoehe, {
  let oben(y) = hs-hoehe - y

  // Ziele
  t((0, oben(0.4)), [Schutzziele von SSL v3:], size: 16pt, fill: grau, anchor: "west")
  let ziel(x, titel, text-unten) = {
    kachel((x, oben(3.1)), (x + 8.2, oben(0.9)), fill: blau-hell, stroke: blau)
    t((x + 4.1, oben(1.65)), titel, size: 19pt, weight: "bold")
    t((x + 4.1, oben(2.45)), text-unten, size: 14pt, fill: grau)
  }
  ziel(0, [Vertraulichkeit], [Nur der Empfänger liest mit])
  ziel(8.9, [Integrität], [Nachrichten bleiben unverändert])
  ziel(17.8, [Authentizität], [Der Partner ist echt])

  // Diagramm
  draw.content((0, oben(hs-diagramm-oben)), hs-diagramm(s), anchor: "north-west")

  // Erklärungen rechts, auf der Höhe der Pfeile
  let erklaerung(nr, body, angriff: false, farbe: none) = {
    let y = hs-zeilen.at(nr - 1)
    t(
      (13.6, oben(y - 0.45)),
      box(width: 12.4cm, align(left, body)),
      size: 15pt,
      fill: if farbe == none { hs-farbe(s, nr, angriff: angriff) } else { farbe },
      anchor: "west",
    )
  }
  erklaerung(1, [Version, Ciphersuites und Zufallswert des Clients])
  erklaerung(2, [Gewählte Ciphersuite und Zufallswert des Servers])
  erklaerung(3, [Zertifikat mit dem öffentlichen Schlüssel des Servers])
  erklaerung(
    4,
    [*Angriffspunkt:* Pre-Master Secret, RSA-verschlüsselt nach PKCS \#1 v1.5],
    angriff: true,
  )
  erklaerung(5, [Beide berechnen aus Pre-Master Secret und Zufallswerten das Master Secret])
  erklaerung(6, [Geschützt mit Schlüsseln aus dem Master Secret])
  erklaerung(7, [Danach: Anwendungsdaten symmetrisch verschlüsselt], farbe: if s >= 8 { blau } else { geist })
})

#let kamera-handshake(s) = if s >= 5 { 7.0 } else { 0 }

// ---------------------------------------------------------------- PKCS #1 v1.5: Padding
#let szene-padding(s) = szene({
  let w = 1.75
  let x0 = 0.75
  let y0 = 6.3
  let h = 1.9
  let slot(i) = x0 + i * w
  let mitte(a, b) = (slot(a) + slot(b + 1)) / 2

  // Block aus k Bytes
  let breit = 14 * w
  draw.line((x0, 10.5), (x0 + breit, 10.5), stroke: kontur(blau, dicke: 1.6pt))
  draw.line((x0, 10.2), (x0, 10.8), stroke: kontur(blau, dicke: 1.6pt))
  draw.line((x0 + breit, 10.2), (x0 + breit, 10.8), stroke: kontur(blau, dicke: 1.6pt))
  t((x0 + breit / 2, 11.3), [$k$ Bytes #text(size: 15pt, fill: grau)[(bei 1024 Bit: 128 Bytes)]], size: 21pt)

  // Zellen. Die Lücken bei 4 und 12 stehen für weitere Bytes.
  // Die Kopfzellen werden mit ihrem Inhalt grün. Färbte sich eine Fläche unter schon sichtbarem
  // Text, läge sie beim Morph kurz über diesem Text.
  let hervor = s >= 1
  let kopf-fill = if hervor { gruen-hell } else { white }
  let kopf-rand = if hervor { gruen } else { blau }
  for i in (0, 1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 13) {
    let fill = if i < 2 { kopf-fill } else { white }
    let rand = if i < 2 { kopf-rand } else { blau }
    draw.rect((slot(i), y0), (slot(i + 1), y0 + h), fill: fill, stroke: kontur(rand, dicke: 1.3pt))
  }
  for i in (4, 12) {
    draw.line((slot(i), y0), (slot(i + 1), y0), stroke: kontur(blau, dicke: 1.3pt, gestrichelt: true))
    draw.line((slot(i), y0 + h), (slot(i + 1), y0 + h), stroke: kontur(blau, dicke: 1.3pt, gestrichelt: true))
    t((slot(i) + w / 2, y0 + h / 2), $dots$, size: 22pt, fill: grau)
  }

  let byte(i, inhalt, farbe) = t((slot(i) + w / 2, y0 + h / 2), mono(inhalt), size: 23pt, fill: farbe, weight: "bold")

  // Beschriftung mit Klammer unter dem Block
  let teil(a, b, titel, unten, farbe) = {
    klammer(slot(a) + 0.08, slot(b + 1) - 0.08, y0 - 0.2, farbe: farbe)
    t(
      (mitte(a, b), y0 - 1.5),
      [#text(weight: "bold", fill: farbe)[#titel] \ #text(size: 14pt, fill: grau)[#unten]],
      size: 17pt,
    )
  }

  if s >= 1 {
    byte(0, [00], gruen)
    byte(1, [02], gruen)
    teil(0, 1, [1\. Header], [Public-Key-Vorgang], gruen)
  }
  if s >= 2 {
    for i in (2, 3, 5, 6) { byte(i, [??], grau) }
    teil(2, 6, [2\. Füllbytes], [mindestens 8, zufällig, nie #mono[00]], grau)
  }
  if s >= 3 {
    byte(7, [00], blau)
    teil(7, 7, [3\. Trenner], [Nullbyte], blau)
    for i in (8, 9, 10, 11, 13) { byte(i, [M], rot) }
    teil(8, 13, [4\. Nachricht], [bei SSL v3: Version und Pre-Master Secret], rot)
    decorations.brace(
      (slot(8) + 0.08, y0 + h + 0.2),
      (slot(10) - 0.08, y0 + h + 0.2),
      amplitude: 0.35,
      stroke: kontur(rot, dicke: 1.6pt),
    )
    t((mitte(8, 9), y0 + h + 1.15), [Version \ #text(size: 14pt)[2 Bytes]], size: 16pt, fill: rot)
    decorations.brace(
      (slot(10) + 0.08, y0 + h + 0.2),
      (slot(14) - 0.08, y0 + h + 0.2),
      amplitude: 0.35,
      stroke: kontur(rot, dicke: 1.6pt),
    )
    t((mitte(10, 13), y0 + h + 1.15), [Pre-Master Secret \ #text(size: 14pt)[46 Bytes]], size: 16pt, fill: rot)
  }
  if s >= 4 {
    kachel((3.0, 0.2), (23.0, 2.35), fill: gruen-hell, stroke: gruen)
    t(
      (13.0, 1.28),
      [Nach dem Entschlüsseln prüft der Server: \ Beginnt der Block mit #text(fill: gruen, weight: "bold", mono[00 02])?],
      size: 21pt,
    )
  }
})
