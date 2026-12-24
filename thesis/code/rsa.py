from __future__ import annotations

import math
from typing import NamedTuple

from Crypto.Random import get_random_bytes
from Crypto.Util import number

KEY_SIZE_BITS = 1024


def ceildiv(a: int, b: int) -> int:
  return a // b + (a % b > 0)


class PublicKey:
  def __init__(self, n: int, e: int):
    self.n = n
    self.e = e

  def encrypt(self, m: bytes) -> bytes:
    """
    Verschluesselung mit PKCS#1 v1.5 Padding
    https://datatracker.ietf.org/doc/html/rfc2313#section-8.1
    """
    k = ceildiv(self.n.bit_length(), 8)

    if len(m) > k - 11:
      raise ValueError("Nachricht zu lang fuer PKCS#1 v1.5")

    # Erzeuge Padding (PS darf nicht 0x00 sein)
    ps_len = k - 3 - len(m)
    padding = b''
    while len(padding) < ps_len:
      _bytes = get_random_bytes(ps_len - len(padding))
      padding += bytes(b for b in _bytes if b != 0)  # Filtert 0x00 heraus

    # Gepolsterte Nachricht im Format: $\texttt{EM = 00 || 02 || PS || 00 || M}$
    em = b'\x00\x02' + padding + b'\x00' + m
    em_int = number.bytes_to_long(em)

    # $c = m^e mod n$
    cipher_int = pow(em_int, self.e, self.n)
    print(em_int, cipher_int)
    return number.long_to_bytes(cipher_int, k)


class PrivateKey:
  def __init__(self, n: int, d: int):
    self.n = n
    self.d = d
    
  def decrypt(self, m: bytes) -> bytes:
    """
    Entschluesselung mit PKCS#1 v1.5 Padding
    https://datatracker.ietf.org/doc/html/rfc3447#section-9.1
    """
    k = ceildiv(self.n.bit_length(), 8)

    cipher_int = number.bytes_to_long(m)
    decrypted_int = pow(cipher_int, self.d, self.n) # $m = c^d \mod n$
    decrypted_block = number.long_to_bytes(decrypted_int, k)

    # Ueberpruefe PKCS#1 v1.5 Padding (vereinfacht)
    if not decrypted_block.startswith(b'\x00\x02'):
      raise ValueError("Ungueltiges Padding")

    # Entferne Padding
    _, _, message = decrypted_block.split(b'\x00', 3)
    return message


class KeyPair(NamedTuple):
  public_key: PublicKey
  private_key: PrivateKey

  @staticmethod
  def generate(bits=KEY_SIZE_BITS) -> KeyPair:
    p = number.getPrime(bits // 2)
    q = number.getPrime(bits // 2)
    n = p * q
    phi = (p - 1) * (q - 1)
    e = 65537
    
    # Stelle sicher, dass $e$ teilerfremd zu phi ist
    while math.gcd(e, phi) != 1:
        e += 2

    # Berechne $d$ so, dass $d * e \equiv 1 \mod \varphi(n)$
    d = pow(e, -1, phi)
  
    public = PublicKey(n, e)
    private = PrivateKey(n, d)

    return KeyPair(public, private)
