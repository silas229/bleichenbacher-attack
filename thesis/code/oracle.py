from __future__ import annotations

from Crypto.Util import number

from rsa import ceildiv, KeyPair, KEY_SIZE_BITS


class Oracle:
  def __new__(cls, bits: int = KEY_SIZE_BITS,  *args, **kwargs):
    cls.keypair = KeyPair.generate(bits)
    return super().__new__(cls)

  def get_public_key(self):
    return self.keypair.public_key

  def check_pkcs_conform(self, cipher: int) -> bool:
    """
    Ueberprueft, ob der gegebene Chiffretext dem PKCS#1 v1.5 Padding entspricht.
    """
    pk = self.keypair.private_key
    modulus_len_bytes = ceildiv(pk.n.bit_length(), 8)

    # Ueberpruefe, ob $c < n$
    if cipher >= pk.n:
      return False

    message = pow(cipher, pk.d, pk.n) # $m = c^d \mod n$
  
    decrypted_block = number.long_to_bytes(message, modulus_len_bytes)

    return decrypted_block.startswith(b'\x00\x02')


if __name__ == "__main__":
  oracle = Oracle()
  public_key = oracle.get_public_key()
  message = b"This is a test"
  print("Original:", message)
  cipher = public_key.encrypt(message)
  print("Encrypted:", cipher.hex())

  # Ueberpruefe PKCS#1 v1.5 Padding
  print(oracle.check_pkcs_conform(number.bytes_to_long(cipher)))
