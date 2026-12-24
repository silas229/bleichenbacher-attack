import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import matplotlib.patches as patches
from matplotlib.gridspec import GridSpec
import matplotlib.ticker as ticker


def plot(s_values: list[int], intervals: list[list[tuple[int, int]]], B2: int, B3: int, key_size: int, figsize=(12, 8)):
  #plt.style.use('ggplot')
  plt.rcParams.update({
    "font.family": "serif",  # use serif/main font for text elements
    "text.usetex": True,  # use inline math for ticks
    "pgf.rcfonts": False  # don't setup fonts from rc parameters
  })

  s_values = list(map(lambda v: v // pow(2, key_size/2), s_values))

  iterations = list(range(1, len(s_values) + 1))
  # Daten für s-Werte vorbereiten
  s_values_df = pd.DataFrame({
    'Iteration': iterations,
    's-Wert': s_values
  })

  # Daten für Intervallbreiten vorbereiten
  interval_widths = []
  interval_counts = []

  for iter_intervals in intervals:
    total_width = sum(b - a for a, b in iter_intervals)
    width_relative = total_width / (B3 - B2)  # Normalisiert auf [0, 1]
    interval_widths.append(width_relative)
    interval_counts.append(len(iter_intervals))

  interval_df = pd.DataFrame({
    'Iteration': iterations,
    'Relative Breite': interval_widths,
    'Anzahl Intervalle': interval_counts
  })

  # Figure und Subplots erstellen
  fig = plt.figure(figsize=figsize)
  gs = GridSpec(3, 2, width_ratios=[1, 1.5], height_ratios=[1, 1, 1])

  # Plot 1: s-Werte
  ax1 = fig.add_subplot(gs[0, 0])
  ax1.semilogy(s_values_df['Iteration'], s_values_df['s-Wert'], '-', color='#FF5733', linewidth=1)

  ax1.set_title('Entwicklung der s-Werte', fontsize=14, pad=10)
  ax1.set_xlabel('Iteration')
  ax1.set_ylabel('s-Wert')

  # Plot 2: Intervallbreiten
  ax2 = fig.add_subplot(gs[1, 0], sharex=ax1)
  ax2.semilogy(interval_df['Iteration'], interval_df['Relative Breite'], '-', color='#3498DB', linewidth=1)

  ax2.set_title('Intervalleingrenzung über Zeit', fontsize=14, pad=10)
  ax2.set_xlabel('Iteration')
  ax2.set_ylabel('Relative Breite')
  
  # Plot 3: Intervallanzahl
  ax3 = fig.add_subplot(gs[2, 0])
  ax3.semilogx(interval_df['Iteration'], interval_df['Anzahl Intervalle'], '-', color='#2ECC71', linewidth=1, label='Anzahl Intervalle')
  ax3.grid()
  ax3.grid(which="minor", color="0.9")
  ax3.set_ylim(0, max(interval_df['Anzahl Intervalle']) + 1)
  ax3.set_xlabel('Iteration')
  ax3.set_ylabel('Anzahl')
  ax3.yaxis.set_major_locator(ticker.MaxNLocator(integer=True))

  # Plot 4: Intervallvisualisierung mit voller Höhe auf der rechten Seite
  ax4 = fig.add_subplot(gs[:, 1])

  # Skalierungsfaktor für die Anzeige
  interval_height = 0.7

  ymin = min(map(lambda iv:iv[0], intervals[0]))
  ymax = max(map(lambda iv:iv[1], intervals[0]))
  ydiff = ymax - ymin
  
  solution = intervals[-1][0][0]
  
  ax4.axvline(x=(solution - ymin) / ydiff, color='red', linestyle='--', label='Lösung', linewidth=.5)
  ax4.legend()

  # Intervalle zeichnen
  for idx, (iter_num, iter_intervals) in enumerate(zip(iterations, intervals[10:])):
    y_pos = iter_num

    for i, (a, b) in enumerate(iter_intervals):
      # Skaliere die Intervalle auf [0, 1]
      a_scaled = (a - ymin) / ydiff
      b_scaled = (b - ymin) / ydiff
      width = b_scaled - a_scaled

      # Verschiedene Blautöne für mehrere Intervalle
      blue_shade = 0.7 - (i * 0.15) if i < 3 else 0.3

      ax4.add_patch(
        patches.Rectangle(
          (a_scaled, y_pos - interval_height / 2), width, interval_height,
          alpha=0.7, facecolor=plt.cm.Blues(blue_shade),
          edgecolor='navy', linewidth=1
        )
      )

  # Achsen anpassen
  ax4.set_xlim(-0.05, 1.05)
  ax4.set_ylim(0.5, len(iterations) + 1)
  ax4.set_xlabel('Intervallbreite')
  # ax4.set_yticks(y_positions)
  ax4.invert_yaxis()
  ax4.set_yscale('log')
  ax4.xaxis.set_major_locator(ticker.MaxNLocator(integer=True))
  ax4.set_ylabel('Iteration')
  ax4.tick_params(
    axis='x',  # changes apply to the x-axis
    which='both',  # both major and minor ticks are affected
    bottom=False,  # ticks along the bottom edge are off
    top=False,  # ticks along the top edge are off
    labelbottom=False)  # labels along the bottom edge are off
  ax4.set_title('Intervallvisualisierung', fontsize=14, pad=10)

  # Gesamttitel und Info
  #plt.suptitle(f'Bleichenbacher-Angriff Visualisierung ({key_size}-Bit RSA)', fontsize=16, y=0.98)

  plt.tight_layout()
  plt.subplots_adjust(top=0.92, bottom=0.08)

  plt.savefig(f'vis-{key_size}.png', dpi=300, bbox_inches='tight')
  plt.savefig(f'vis-{key_size}.pgf', format='pgf')

  return fig, (ax1, ax2, ax4)


# Beispiel für die Verwendung
if __name__ == "__main__":
  # Beispieldaten
  key_size = 512  # Schlüsselgröße in Bits
  k = key_size // 8  # Schlüsselgröße in Bytes
  B = 2 ** (8 * (k - 2))
  B2 = 2 * B
  B3 = 3 * B
  n = 112233445566778899  # Beispiel RSA-Modulus

  # Beispiel s-Werte
  s_values = [100, 150, 200, 300, 450, 600]

  # Beispielintervalle für jede Iteration
  # Format: Liste von Listen von (a, b)-Tupeln
  intervals = [
    [(B2, B3 - 1)],  # Iteration 1: Das gesamte Intervall
    [(B2, B2 + (B3 - B2) // 3), (B2 + (B3 - B2) // 2, B3 - 1)],  # Iteration 2: Zwei Intervalle
    [(B2 + (B3 - B2) // 4, B2 + (B3 - B2) // 2.5), (B2 + (B3 - B2) // 1.8, B3 - (B3 - B2) // 4)],  # Iteration 3
    [(B2 + (B3 - B2) // 3, B3 - (B3 - B2) // 3)],  # Iteration 4: Ein Intervall
    [(B2 + (B3 - B2) // 2.5, B2 + (B3 - B2) // 1.5)],  # Iteration 5: Kleineres Intervall
    [(B2 + (B3 - B2) // 2, B2 + (B3 - B2) // 2)]  # Iteration 6: Einzelner Wert (Lösung)
  ]

  # Visualisierung erstellen
  fig, axes = plot(
    s_values, intervals, B2, B3, key_size,
  )

  plt.show()
