#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "inhalt.typ": *
#import "bausteine.typ": (
  fenster, folie-breite, folie-hoehe, folien-rand, seitenzahl, szene-oben, titel-hoehe, titelzeile,
)
#import "szenen.typ": szenen

#set text(font: ("Barlow", "Noto Sans"), lang: "de", size: 20pt, fill: blau)
#set block(spacing: 0pt)
#set par(spacing: 0pt, leading: 0.5em)

#show: simple-theme.with(
  aspect-ratio: "16-9",
  primary: blau,
  header: none,
  footer: none,
  footer-right: none,
  subslide-preamble: none,
  config-page(width: folie-breite, height: folie-hoehe, margin: (x: folien-rand, top: folien-rand, bottom: 0cm)),
  config-common(new-section-slide-fn: none, breakable: false, show-strong-with-alert: false),
  config-info(title: [Adaptive-Chosen-Ciphertext-Angriff auf RSA], author: [Lennard Sonntag und Silas Meyer]),
)

#title-slide(
  config: config-page(
    background: image("titelbild.jpeg", width: 100%, height: 100%, fit: "cover"),
    margin: (x: folien-rand, y: folien-rand),
  ),
)[
  #place(top + left, dx: -0.5cm, dy: -0.25cm, image("ostfalia-weiss.png", width: 5.2cm))
  #v(3.0cm)
  #align(center)[
    #set text(fill: white)
    #text(size: 33pt, weight: "bold")[Adaptive-Chosen-Ciphertext-Angriff auf RSA]

    #v(0.7cm)
    #text(size: 19pt)[Der Angriff nach Bleichenbacher auf SSL v3]

    #place(bottom + center, text(size: 15pt)[Seminararbeit von Lennard Sonntag und Silas Meyer])
  ]
]

#speaker-note[
  Einstieg, 20 Sekunden. Thema: ein Angriff, der RSA-verschlüsselte Nachrichten ohne den privaten Schlüssel entschlüsselt.
  Der Vortrag dauert etwa 20 Minuten.
]

#for (nummer, (folie, sz)) in folien.zip(szenen).enumerate() {
  slide(repeat: sz.schritte, self => {
    let schritt = self.subslide - 1
    let kamera = if "kamera" in sz { (sz.kamera)(schritt) } else { 0 }
    titelzeile(folie.titel, folie.abschnitt)
    v(szene-oben - folien-rand - titel-hoehe)
    fenster((sz.szene)(schritt), kamera: kamera)
    place(bottom + right, dy: -0.45cm, seitenzahl(nummer + 2))
  })
  speaker-note[
    #text(weight: "bold")[Folie #(nummer + 2): #folie.titel]

    Zeitbudget: #folie.dauer Sekunden.

    #list(..folie.punkte)
  ]
}
