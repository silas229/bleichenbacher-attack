import time

from Crypto.Util.number import bytes_to_long

from oracle import Oracle
from rsa import ceildiv


def attack(cipher: bytes, oracle: Oracle) -> list[int]:
  """ Gute Ideen uebernommen von: https://github.com/duesee/bleichenbacher """
  s_values = []
  intervals = []
  
  key = oracle.get_public_key()

  n = key.n
  k = len(cipher)
  cipher = bytes_to_long(cipher)
  B = 2 ** (8 * (k - 2))
  B2 = 2 * B
  B3 = 3 * B

  s_old = ceildiv(n, B3) - 1
  m_old = {(B2, B3 - 1)}
  i = 1
  s_new = 1
  oraclecalls = 0
  max_m = 0

  def pkcs_conformant(s: int) -> bool:
    nonlocal oraclecalls
    oraclecalls += 1
    
    # Wegen $(s^e \mod n) c \mod n \equiv (s^e c) \mod n$
    return oracle.check_pkcs_conform((pow(s, key.e, n) * cipher) % n)

  start = time.time()
  while True:
    if i == 1 or len(m_old) >= 2:
      """ Schritt 2.a oder 2.b """
      s_new = s_old + 1  # $s_i > s_{i-1}$
      while not pkcs_conformant(s_new):
        s_new += 1
      print("Gefundenes s_new in Schritt 2.a/2.b:", s_new)

    elif len(m_old) == 1:
      """ Schritt 2.c """
      a, b = list(m_old)[0]

      r = ceildiv(2 * (b * s_old - B2), n)
      found = False
      while not found:
        start_s = ceildiv(B2 + r * n, b)
        end_s = (B3 - 1 + r * n) // a
        for s in range(start_s, end_s + 1):
          if pkcs_conformant(s):
            s_new = s
            # print("Gefundenes s_new Schritt 2.c:", s_new)
            found = True
            break
        if found:
          break
        r += 1

    m_new = set()
    for a, b in m_old:
      """ Schritt 3 """
      r_min = (a * s_new - B3 + 1) // n  # $\floor*{\frac{a s_i-3 B+1}{n}}$

      r_max = ceildiv(b * s_new - B2, n)  # $\ceil*{\frac{b s_i-2 B}{n}}$

      if r_min <= r_max:
        for r in range(r_min, r_max + 1):
          lower = max(a, ceildiv(B2 + r * n, s_new))
          upper = min(b, (B3 - 1 + r * n) // s_new)
          if lower <= upper:  # Schnittmenge muss nicht-leer sein
            m_new |= {(lower, upper)}

    print("M =", m_new)
    max_m = max(len(m_new), max_m)

    i += 1
    s_values.append(s_new)
    intervals.append(list(m_new))

    if len(m_new) == 0:
      raise Exception("Fehler: Leere Menge in Iteration", i)

    if len(m_new) == 1:  # $|M|=1\land M_{i}=\{[ a,\ a]\}$
      x = list(m_new)[0]
      if x[0] == x[1]:
        """ Schritt 4 """
        end = time.time()
        duration = round(end - start)
        em = x[0].to_bytes(k, byteorder='big')

        try:
          sep_idx = em.index(b'\x00', 2) # Finde zweites 0x00
        except ValueError:
          raise ValueError("Kein Padding-Trennzeichen gefunden")

        # Alles nach dem zweiten 0x00 ist die Nachricht
        message = em[sep_idx + 1:].decode(errors='replace')

        print("Loesung:", message, "gefunden in", i, "Iterationen mit", oraclecalls, "Nachrichten in", duration, "Sekunden")
        return [key.n.bit_length(), duration, i, oraclecalls, max_m]

    m_old = m_new
    s_old = s_new

if __name__ == "__main__":
  # Test mit 128-bit bis 4096-bit RSA-Schluesseln
  results = []
  for e in range(7, 13):
    for i in range(0, 20):
      oracle = Oracle(2**e)
      public_key = oracle.get_public_key()
      message = b"test"
      cipher = public_key.encrypt(message)
      results.append(attack(cipher, oracle))

  with open("results/raw.csv", "w") as f:
    f.write("key_size, time, iterations, oracle_calls, max_m\n")
    for result in results:
      f.write(f"{result[0]}, {result[1]}, {result[2]}, {result[3]}, {result[4]}\n")