#import "inhalt.typ": *
#import "bausteine.typ": *

// Jede Szene ist eine Funktion des Schritts (0, 1, 2, …) und zeigt alles bis zu diesem Schritt.

// ---------------------------------------------------------------- RSA: Schlüsselpaar
#let szene-schluessel(s) = szene({
  let zeile(k, nr, label, formel) = {
    let y = 11.45 - 2.35 * k
    t((0, y), [#nr #h(0.3em) #label], size: 16pt, fill: grau, anchor: "west")
    t((0, y - 1.0), formel, size: 25pt, anchor: "west")
  }
  zeile(0, [1], [Zwei Primzahlen wählen], $p = 5, quad q = 11$)
  zeile(1, [2], [Modul berechnen], $n = p dot q = 5 dot 11 = 55$)
  if s >= 1 {
    zeile(2, [3], [Eulersche Funktion], $phi(n) = (p - 1)(q - 1) = 4 dot 10 = 40$)
  }
  if s >= 2 {
    zeile(3, [4], [Öffentlichen Exponenten wählen, $op("ggT")(e, 40) = 1$], $e = 3$)
    zeile(4, [5], [Privaten Exponenten berechnen, $e dot d equiv 1 thick (mod 40)$], $3 dot d equiv 1 thick (mod 40) quad ==> quad d = 27$)
    t((0, 0.35), [Probe: $3 dot 27 = 81 = 2 dot 40 + 1$], size: 15pt, fill: grau, anchor: "west")
  }
  if s >= 3 {
    kachel((17.3, 6.4), (26, 11.8), fill: blau-hell, stroke: blau)
    t((21.65, 10.8), [Öffentlicher Schlüssel], size: 17pt, weight: "bold")
    t((21.65, 9.1), $(n, e) = (55, 3)$, size: 27pt)
    t((21.65, 7.2), [darf jeder kennen], size: 15pt, fill: grau)
    kachel((17.3, 0.4), (26, 5.6), fill: grau-hell, stroke: blau)
    t((21.65, 4.6), [Privater Schlüssel], size: 17pt, weight: "bold")
    t((21.65, 3.0), $d = 27$, size: 27pt)
    t((21.65, 1.1), [bleibt geheim], size: 15pt, fill: grau)
  }
})

// ---------------------------------------------------------------- RSA: Ver- und Entschlüsseln
#let szene-verschluesseln(s) = szene({
  kachel((0, 0.3), (9.2, 11.8), fill: white, stroke: blau)
  kachel((16.8, 0.3), (26, 11.8), fill: white, stroke: blau)
  t((4.6, 10.8), [Alice (Sender)], size: 21pt, weight: "bold")
  t((21.4, 10.8), [Bob (Empfänger)], size: 21pt, weight: "bold")

  t((4.6, 8.9), [Nachricht], size: 15pt, fill: grau)
  t((4.6, 7.8), $m = 9$, size: 30pt, fill: rot)
  t((21.4, 8.9), [Schlüsselpaar], size: 15pt, fill: grau)
  t((21.4, 7.9), [öffentlich: $(n, e) = (55, 3)$], size: 18pt)
  t((21.4, 6.9), [privat: $d = 27$], size: 18pt)

  pfeil((16.5, 9.3), (9.5, 9.3), farbe: blau)
  t((13.0, 10.0), [öffentlicher Schlüssel], size: 15pt)

  if s >= 1 {
    t((4.6, 5.8), [verschlüsseln], size: 15pt, fill: grau)
    t((4.6, 4.8), $#vc = #vm^e mod n$, size: 21pt)
    t((4.6, 3.6), $= 9^3 mod 55$, size: 21pt)
    t((4.6, 2.4), $= 729 mod 55 = #text(fill: gruen, $14$)$, size: 21pt)
    t((4.6, 1.0), [$729 = 13 dot 55 + 14$], size: 14pt, fill: grau)
    pfeil((9.5, 4.8), (16.5, 4.8), farbe: gruen)
    t((13.0, 5.5), $#vc = 14$, size: 21pt, fill: gruen)
  }
  if s >= 2 {
    t((21.4, 5.8), [entschlüsseln], size: 15pt, fill: grau)
    t((21.4, 4.8), $#vm = #vc^d mod n$, size: 21pt)
    t((21.4, 3.6), $= 14^(27) mod 55$, size: 21pt)
    t((21.4, 2.4), $= #text(fill: rot, $9$)$, size: 21pt)
  }
})

// ---------------------------------------------------------------- Homomorphie (Diagramm)
#let diagramm-knoten(x0, y0, inhalt, rand, groesse: 20pt) = {
  kachel((x0, y0), (x0 + 4.5, y0 + 2.5), fill: white, stroke: rand)
  t((x0 + 2.25, y0 + 1.25), inhalt, size: groesse)
}

#let homomorphie-diagramm(a, b, c, d, groesse: 20pt) = {
  if a != none { diagramm-knoten(0, 8.8, a, rot, groesse: groesse) }
  if b != none { diagramm-knoten(8.9, 8.8, b, rot, groesse: groesse) }
  if c != none { diagramm-knoten(0, 1.4, c, gruen, groesse: groesse) }
  if d != none { diagramm-knoten(8.9, 1.4, d, gruen, groesse: groesse) }
}

#let szene-homomorphie(s) = szene({
  homomorphie-diagramm(
    groesse: 18pt,
    $#vm$,
    if s >= 1 { $#vm dot #vs$ },
    $#vc = #vm^e mod n$,
    if s >= 2 { $(#vm dot #vs)^e mod n$ },
  )
  pfeil((2.25, 8.5), (2.25, 4.2), farbe: blau)
  t((2.65, 6.35), [verschlüsseln], size: 15pt, fill: grau, anchor: "west")
  if s >= 1 {
    pfeil((4.75, 10.05), (8.65, 10.05), farbe: orange)
    t((6.7, 10.8), $dot #vs$, size: 22pt)
  }
  if s >= 2 {
    pfeil((11.15, 8.5), (11.15, 4.2), farbe: blau)
    t((10.75, 6.35), [verschlüsseln], size: 15pt, fill: grau, anchor: "east")
    pfeil((4.75, 2.65), (8.65, 2.65), farbe: orange)
    t((6.7, 3.4), $dot #vs^e mod n$, size: 19pt)
    t((20.3, 11.4), [Es gilt], size: 15pt, fill: grau)
    t((20.3, 10.2), $#vc dot (#vs^e mod n)$, size: 26pt)
    t((20.3, 9.0), $= (#vm dot #vs)^e mod n$, size: 26pt)
  }
  if s >= 3 {
    t((14.6, 7.3), [Beweis], size: 15pt, fill: grau, anchor: "west")
    t((14.6, 6.4), $#vc dot (#vs^e mod n) = (#vm^e mod n) dot (#vs^e mod n)$, size: 17pt, anchor: "west")
    t((14.6, 5.65), [$c$ einsetzen], size: 13pt, fill: grau, anchor: "west")
    t((14.6, 4.7), $= (#vm^e dot #vs^e) mod n$, size: 17pt, anchor: "west")
    t((14.6, 3.95), [Rechnen mit Rest], size: 13pt, fill: grau, anchor: "west")
    t((14.6, 3.0), $= (#vm dot #vs)^e mod n$, size: 17pt, anchor: "west")
    t((14.6, 2.25), [gleicher Exponent], size: 13pt, fill: grau, anchor: "west")
  }
})

// ---------------------------------------------------------------- Homomorphie am Beispiel
#let szene-beispiel(s) = szene({
  homomorphie-diagramm(
    $#vm = 9$,
    if s >= 1 { $#vm dot #vs = 18$ },
    $#vc = 14$,
    if s >= 2 { $#vcp = 2$ },
  )
  pfeil((2.25, 8.5), (2.25, 4.2), farbe: blau)
  t((2.65, 6.35), $9^3 mod 55$, size: 17pt, fill: grau, anchor: "west")
  t((14.6, 11.2), [Wir wählen $#vs = 2$], size: 21pt, anchor: "west")
  if s >= 1 {
    pfeil((4.75, 10.05), (8.65, 10.05), farbe: orange)
    t((6.7, 10.8), $dot 2$, size: 22pt)
    t((14.6, 10.0), $#vm dot #vs = 9 dot 2 = 18$, size: 21pt, anchor: "west")
  }
  if s >= 2 {
    pfeil((4.75, 2.65), (8.65, 2.65), farbe: orange)
    t((6.7, 3.4), $dot 2^3 mod 55$, size: 18pt)
    t((14.6, 8.3), $#vc dot #vs^e mod n$, size: 21pt, anchor: "west")
    t((14.6, 7.3), $= 14 dot 8 mod 55$, size: 21pt, anchor: "west")
    t((14.6, 6.3), $= 112 mod 55 = #text(fill: gruen, $2$)$, size: 21pt, anchor: "west")
  }
  if s >= 3 {
    pfeil((11.15, 8.5), (11.15, 4.2), farbe: blau)
    t((10.75, 6.35), $18^3 mod 55$, size: 17pt, fill: grau, anchor: "east")
    t((14.6, 4.5), [Probe: $(#vm dot #vs)^e mod n$], size: 19pt, anchor: "west")
    t((14.6, 3.5), [$= 18^3 mod 55 = 5832 mod 55 = #text(fill: gruen, $2$)$ #text(fill: blau)[$checkmark$]], size: 19pt, anchor: "west")
    t((14.6, 2.6), [Der Server entschlüsselt:], size: 18pt, anchor: "west")
    t((14.6, 1.6), $2^(27) mod 55 = 18 = 9 dot 2$, size: 20pt, anchor: "west")
  }
})
