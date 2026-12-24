#import "szenen-grundlagen.typ": *
#import "szenen-handshake.typ": *
#import "szenen-angriff.typ": *
#import "szenen-folgen.typ": *

// Pro Folie: Anzahl der Schritte, die Szene als Funktion des Schritts und optional die Kamera (Scrollen).
#let szenen = (
  (schritte: 1, szene: szene-ablauf),
  (schritte: 4, szene: szene-schluessel),
  (schritte: 3, szene: szene-verschluesseln),
  (schritte: 4, szene: szene-homomorphie),
  (schritte: 4, szene: szene-beispiel),
  (schritte: 9, szene: szene-handshake, kamera: kamera-handshake),
  (schritte: 5, szene: szene-padding),
  (schritte: 5, szene: szene-angriffsidee),
  (schritte: 5, szene: szene-paritaet),
  (schritte: 4, szene: szene-zahlenraum),
  (schritte: 4, szene: szene-suche),
  (schritte: 4, szene: szene-intervall),
  (schritte: 5, szene: szene-rechenbeispiel),
  (schritte: 3, szene: szene-optimiert),
  (schritte: 5, szene: szene-ablauf-angriff),
  (schritte: 3, szene: szene-ergebnis),
  (schritte: 4, szene: szene-drown),
  (schritte: 5, szene: szene-risiko),
  (schritte: 3, szene: szene-gegenmassnahmen),
  (schritte: 2, szene: szene-fazit),
  (schritte: 1, szene: szene-quellen),
)
