import unittest

from password_codec import (
    MAX_BYTES, decode_bytes, decode_text, encode_bytes, encode_text,
    windows_bytes, windows_text,
)

# Synthetic profile, unrelated to any production credentials or offsets.
OFFSETS = bytes(range(1, MAX_BYTES + 1))


class PasswordCodecTests(unittest.TestCase):
    def test_known_vector(self):
        self.assertEqual(encode_bytes(b"ABC", offsets=OFFSETS), b"BDF")
        self.assertEqual(decode_bytes(b"BDF", offsets=OFFSETS), b"ABC")

    def test_wraparound(self):
        original = bytes((255, 254, 253))
        self.assertEqual(encode_bytes(original, offsets=OFFSETS), b"\0" * 3)
        self.assertEqual(decode_bytes(b"\0" * 3, offsets=OFFSETS), original)

    def test_full_byte_domain(self):
        for value in range(256):
            data = bytes([value]) * MAX_BYTES
            self.assertEqual(
                decode_bytes(encode_bytes(data, offsets=OFFSETS), offsets=OFFSETS),
                data,
            )

    def test_windows1252_all_bytes(self):
        data = bytes(range(256))
        self.assertEqual(windows_bytes(windows_text(data)), data)
        self.assertEqual(windows_bytes("€é‘"), bytes((0x80, 0xE9, 0x91)))
        self.assertEqual(windows_text(b"\x81"), "\u0081")

    def test_text_preserves_spaces(self):
        original = " €é "
        self.assertEqual(decode_text(encode_text(original, offsets=OFFSETS),
                                     offsets=OFFSETS), original)

    def test_empty_and_boundary(self):
        for size in (0, 1, MAX_BYTES):
            original = b"X" * size
            self.assertEqual(len(encode_bytes(original, offsets=OFFSETS)), size)

    def test_invalid_length(self):
        for transform in (encode_bytes, decode_bytes):
            with self.assertRaises(ValueError):
                transform(b"A" * (MAX_BYTES + 1), offsets=OFFSETS)
            with self.assertRaises(ValueError):
                transform(b"A", offsets=b"")
            with self.assertRaises(ValueError):
                transform(b"A", offsets=OFFSETS + b"X")

    def test_unsupported_text(self):
        with self.assertRaises(ValueError):
            encode_text("😀", offsets=OFFSETS)


if __name__ == "__main__":
    unittest.main()
