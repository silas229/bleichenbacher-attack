// Farben und Texte der Präsentation. Die Bilder stehen in szenen.typ.

// Farben aus dem Ostfalia-Design der PowerPoint (Theme "Ostfalia")
#let blau = rgb("#003a79")
#let gruen = rgb("#7ab51d")
#let rot = rgb("#e2001a")
#let hellblau = rgb("#009ee0")
#let orange = rgb("#ee7f00")

// Flächen und Nebentext
#let blau-hell = blau.lighten(91%)
#let blau-mittel = blau.lighten(60%)
#let grau = rgb("#6b7685")
#let grau-hell = rgb("#eef1f4")
#let grau-linie = rgb("#c3cad3")
#let gruen-hell = gruen.lighten(78%)
#let orange-hell = orange.lighten(80%)
#let rot-hell = rot.lighten(85%)
#let hellblau-hell = hellblau.lighten(85%)
#let geist = blau.lighten(86%)

// Variablen: m rot, c und c' grün, s orange, r hellblau

// Eine Folie pro Eintrag: Titel, Abschnitt, Zeitbudget in Sekunden und Stichpunkte für die Notizen.
#let folien = (
  (
    titel: [Ablauf],
    abschnitt: [],
    dauer: 15,
    punkte: (
      [Vier Teile: Grundlagen, Angriff, Folgen und Fazit.],
      [Ziel des Angriffs: eine RSA-verschlüsselte Nachricht entschlüsseln, ohne den privaten Schlüssel zu kennen.],
    ),
  ),
  (
    titel: [RSA: Schlüsselpaar erzeugen],
    abschnitt: [Grundlagen],
    dauer: 60,
    punkte: (
      [Asymmetrisch heißt: ein öffentlicher Schlüssel zum Verschlüsseln, ein privater zum Entschlüsseln.],
      [Zahlenbeispiel mit $p = 5$ und $q = 11$: $n = 55$, $phi(n) = 40$, $e = 3$, $d = 27$.],
      [Probe für $d$: $3 dot 27 = 81 = 2 dot 40 + 1$.],
    ),
  ),
  (
    titel: [RSA: Verschlüsseln und Entschlüsseln],
    abschnitt: [Grundlagen],
    dauer: 50,
    punkte: (
      [$mod$ heißt: Rest bei der Division. $729 = 13 dot 55 + 14$.],
      [Verschlüsseln: $c = m^e mod n = 14$. Entschlüsseln: $c^d mod n = 9$.],
    ),
  ),
  (
    titel: [Multiplikative Homomorphie],
    abschnitt: [Grundlagen],
    dauer: 70,
    punkte: (
      [Grundlage des Angriffs: Wer $c$ mit $s^e$ multipliziert, multipliziert den Klartext mit $s$.],
      [Der Angreifer kennt $n$ und $e$ und kann $c dot s^e mod n$ selbst berechnen.],
      [Beweis in drei Zeilen: einsetzen, Potenzgesetz, Modulo-Regel.],
    ),
  ),
  (
    titel: [Homomorphie mit #emph[n] = 55 und #emph[s] = 2],
    abschnitt: [Grundlagen],
    dauer: 45,
    punkte: (
      [$n = 55$, $m = 9$, $c = 14$, $s = 2$: $14 dot 2^3 mod 55 = 2$.],
      [Der Server entschlüsselt $2^(27) mod 55 = 18 = 9 dot 2$.],
    ),
  ),
  (
    titel: [SSL v3: Handshake mit RSA-Schlüsselaustausch],
    abschnitt: [Grundlagen],
    dauer: 100,
    punkte: (
      [Ziele: Vertraulichkeit, Integrität, Authentizität.],
      [Die Hello-Nachrichten legen Version, Zufallswerte und Verfahren fest. Das Zertifikat enthält den öffentlichen Schlüssel.],
      [ClientKeyExchange: Das Pre-Master Secret geht RSA-verschlüsselt zum Server. Das ist der Angriffspunkt.],
      [Aus Pre-Master Secret und Zufallswerten entsteht das Master Secret, danach ist alles verschlüsselt.],
    ),
  ),
  (
    titel: [PKCS \#1 v1.5: Aufbau des Blocks],
    abschnitt: [Grundlagen],
    dauer: 50,
    punkte: (
      [Vor dem Verschlüsseln wird die Nachricht in einen Block aus $k$ Bytes gepackt.],
      [Die Zufallsbytes machen die Verschlüsselung nichtdeterministisch.],
      [Der Server prüft nach dem Entschlüsseln, ob der Block mit 00 02 beginnt.],
    ),
  ),
  (
    titel: [Angriffsidee: Der Server als Orakel],
    abschnitt: [Angriff],
    dauer: 70,
    punkte: (
      [Der Angreifer fängt $c$ ab (Man-in-the-Middle) und schickt veränderte Ciphertexte $c'$ an den Server.],
      [Der Server entschlüsselt $c'$ und reagiert unterschiedlich, je nachdem, ob der Block mit 00 02 beginnt.],
      [Diese Antwort ist das Orakel: ein Bit pro Anfrage.],
    ),
  ),
  (
    titel: [Vereinfachtes Orakel: Parität],
    abschnitt: [Angriff],
    dauer: 75,
    punkte: (
      [Vereinfachtes Orakel: Der Server antwortet, ob die entschlüsselte Zahl gerade ist.],
      [$n = 15$ und $m = 4$. Mit jeder Antwort halbiert sich der Bereich.],
      [Das Padding-Orakel funktioniert nach demselben Prinzip, nur mit dem Fenster von 2B bis 3B-1.],
    ),
  ),
  (
    titel: [Zahlenraum gültiger Blöcke: 2#emph[B] bis 3#emph[B] - 1],
    abschnitt: [Angriff],
    dauer: 50,
    punkte: (
      [$B = 2^(8(k-2))$. Jeder Block, der mit 00 02 beginnt, liegt zwischen $2B$ und $3B - 1$.],
      [Das Anfangsintervall ist $M_0 = [2B, 3B - 1]$. Es enthält $m$.],
    ),
  ),
  (
    titel: [Suche nach einem s mit gültigem Padding],
    abschnitt: [Angriff],
    dauer: 60,
    punkte: (
      [Mit jedem größeren $s$ wächst $s dot m mod n$ um $m$ und läuft bei $n$ wieder bei 0 los.],
      [Erst ab $s_1 = ceil(n slash (3B))$ gibt es einen Umlauf um $n$, vorher kann kein $s$ im Fenster landen.],
      [Das Orakel antwortet mit _Ja_, sobald $s dot m mod n$ im Fenster liegt.],
    ),
  ),
  (
    titel: [Intervall eingrenzen],
    abschnitt: [Angriff],
    dauer: 75,
    punkte: (
      [$r$ zählt die Umläufe: $m dot s - r dot n$ liegt im Fenster.],
      [Nach $m$ umgestellt: untere und obere Grenze für $m$.],
      [Für jedes mögliche $r$ entsteht ein Intervall. Es wird mit dem bisherigen $M_(i-1)$ geschnitten.],
    ),
  ),
  (
    titel: [Intervall eingrenzen mit #emph[n] = 1000],
    abschnitt: [Angriff],
    dauer: 50,
    punkte: (
      [$n = 1000$, $B = 100$, $M_0 = [200, 299]$ und $m = 250$.],
      [Erste Suche: $s = 5$, $r = 1$ ergibt $M_1 = [240, 259]$.],
      [Danach bleibt ein Intervall, also optimierte Suche: $s = 13$ ergibt $[247, 253]$, $s = 29$ ergibt $[249, 251]$.],
      [$s = 61$, $r = 15$ ergibt $M_4 = {[250, 250]}$, also $m = 250$.],
    ),
  ),
  (
    titel: [Optimierte Suche bei einem Intervall],
    abschnitt: [Angriff],
    dauer: 30,
    punkte: (
      [Bleibt nur noch ein Intervall $[a, b]$, wird erst $r$ gewählt und dann $s$ passend dazu gesucht.],
      [Dadurch halbiert sich der Bereich in jeder Runde ungefähr.],
    ),
  ),
  (
    titel: [Ablauf des Angriffs],
    abschnitt: [Angriff],
    dauer: 50,
    punkte: (
      [Schritt 2: passendes $s$ suchen. Schritt 3: Intervalle berechnen.],
      [Mehr als ein Intervall: weiter mit 2.b. Genau ein Intervall: 2.c. Ein einzelner Wert: Schritt 4.],
    ),
  ),
  (
    titel: [Ergebnis und Aufwand],
    abschnitt: [Angriff],
    dauer: 40,
    punkte: (
      [Am Ende gilt $|M| = 1$ und $M = {[a, a]}$. Dann ist $m = a$.],
      [Laufzeit unserer Implementierung: Median etwa 1 s bei 128 Bit, 1,5 min bei 1024 Bit und 2,4 h bei 4096 Bit. Die y-Achse ist logarithmisch.],
      [Die Streuung ist groß, weil die erste Suche je nach Nachricht unterschiedlich viele Anfragen braucht.],
      [Bleichenbacher schätzte bei 1024 Bit 300 000 bis 2 Millionen Anfragen: die Million Message Attack.],
    ),
  ),
  (
    titel: [DROWN: Bleichenbacher-Angriff über SSL v2],
    abschnitt: [Folgen],
    dauer: 45,
    punkte: (
      [Ein Server, der noch SSL v2 anbietet und denselben RSA-Schlüssel nutzt, wird zum Orakel.],
      [Der Angreifer fängt eine moderne TLS-Verbindung ab und entschlüsselt sie über die SSL-v2-Schwachstelle.],
    ),
  ),
  (
    titel: [Aktuelles Risiko: Protokollunterstützung],
    abschnitt: [Folgen],
    dauer: 35,
    punkte: (
      [SSL Pulse, Top 150 000 Websites, Stand 11/2024.],
      [SSL v2 und v3 sind selten geworden. SSL v2 ist durch DROWN angreifbar, SSL v3 durch POODLE. Beide sind per RFC verboten (RFC 6176, RFC 7568).],
      [TLS 1.0 und 1.1 sind seit 2021 abgekündigt (RFC 8996), aber noch weit verbreitet.],
      [TLS 1.2 erlaubt weiterhin RSA-Schlüsselaustausch mit PKCS \#1 v1.5. Fehlerhafte Implementierungen liefern dort noch ein Bleichenbacher-Orakel (ROBOT, 2017). TLS 1.3 kennt keinen RSA-Schlüsselaustausch mehr.],
    ),
  ),
  (
    titel: [Gegenmaßnahmen],
    abschnitt: [Folgen],
    dauer: 55,
    punkte: (
      [Einheitliche Fehlermeldungen schwächen das Orakel.],
      [OAEP verwendet zufälliges Padding und schützt gegen adaptive Angriffe.],
      [ECDHE und TLS 1.3 übertragen keinen mit RSA verschlüsselten Schlüssel mehr.],
    ),
  ),
  (
    titel: [Zusammenfassung],
    abschnitt: [Fazit],
    dauer: 35,
    punkte: (
      [Die Kette: festes Format, Antwort des Servers, Intervall halbiert sich, Klartext.],
      [Gegenmaßnahmen unterbrechen die Kette: OAEP, einheitliche Fehler, TLS 1.3.],
      [Ausgenutzt werden das feste Padding-Format und die unterschiedlichen Antworten des Servers.],
    ),
  ),
  (
    titel: [Quellen],
    abschnitt: [],
    dauer: 5,
    punkte: ([Quellen nennen, dann Fragen.],),
  ),
)
