#import "@preview/animo:0.2.0": *
#import "inhalt.typ": *
#import "bausteine.typ": folie-breite, folie-hoehe, folien-rand, rahmen, szene-oben
#import "szenen.typ": szenen

#set document(
  title: [Adaptive-Chosen-Ciphertext-Angriff auf RSA],
  author: "Lennard Sonntag und Silas Meyer",
)
#set text(font: ("Barlow", "Arial"), lang: "de", size: 20pt, fill: blau)
#set block(spacing: 0pt)
#set par(spacing: 0pt, leading: 0.5em)

// Zwischen Folien harter Schnitt. Bewegt wird nur innerhalb einer Folie: Morph und Scrollen.
#show: animo.with(
  width: folie-breite,
  height: folie-hoehe,
  margin: folien-rand,
  primitive-duration: 0.9,
  transition-duration: 0,
)

#slide(
  background: image("titelbild.jpeg", width: 100%, height: 100%, fit: "cover"),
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

// Jede Folie ist eine Szene. Die Schritte sind Morphs der ganzen Szene. Hat die Szene eine Kamera,
// scrollt der Viewport dabei mit. Der Zustand vor dem Scrollen bekommt eine eigene Handout-Seite,
// weil der Viewport danach einen Teil der Szene nicht mehr zeigt.
#for (nummer, (folie, sz)) in folien.zip(szenen).enumerate() {
  let hat-kamera = "kamera" in sz
  let vor-scrollen(i) = hat-kamera and i + 1 < sz.schritte and (sz.kamera)(i + 1) != (sz.kamera)(i)
  slide(
    overlay: rahmen(folie.titel, folie.abschnitt, nummer + 2),
    animation: {
      import anim: *
      if vor-scrollen(0) { init(handout: true) }
      for i in range(1, sz.schritte) {
        let operationen = (replace("szene", transition: morph())[#(sz.szene)(i)],)
        if hat-kamera and (sz.kamera)(i) != (sz.kamera)(i - 1) {
          operationen.push(pan(y: (sz.kamera)(i) * 1cm))
        }
        sub(handout: if vor-scrollen(i) { true } else { auto }, ..operationen)
      }
    },
  )[
    #v(szene-oben - folien-rand)
    #tag("szene", wrap: block)[#(sz.szene)(0)]
  ]
}
