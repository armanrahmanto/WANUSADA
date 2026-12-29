"""Offline reference for a legacy 34-byte positional-offset field.

The profile offsets must be supplied by an authorized local operator.
This is reversible obfuscation, not secure password storage.
"""

MAX_BYTES = 34
# Browser Windows-1252 maps these five otherwise undefined byte slots to C1.
_C1 = frozenset((0x81, 0x8D, 0x8F, 0x90, 0x9D))
_TEXT = tuple(chr(i) if i in _C1 else bytes([i]).decode("cp1252")
              for i in range(256))
_BYTES = {char: i for i, char in enumerate(_TEXT)}


def windows_bytes(text: str) -> bytes:
    if not isinstance(text, str):
        raise TypeError("expected str")
    try:
        return bytes(_BYTES[char] for char in text)
    except KeyError:
        raise ValueError("character not representable in Windows-1252") from None


def windows_text(data: bytes) -> str:
    if not isinstance(data, bytes):
        raise TypeError("expected bytes")
    return "".join(_TEXT[value] for value in data)


def _transform(data: bytes, offsets: bytes, direction: int) -> bytes:
    if not isinstance(data, bytes) or not isinstance(offsets, bytes):
        raise TypeError("data and offsets must be bytes")
    if len(offsets) != MAX_BYTES or len(data) > MAX_BYTES:
        raise ValueError("profile must contain 34 offsets; data at most 34 bytes")
    return bytes((value + direction * offset) % 256
                 for value, offset in zip(data, offsets))


def encode_bytes(data: bytes, *, offsets: bytes) -> bytes:
    return _transform(data, offsets, 1)


def decode_bytes(data: bytes, *, offsets: bytes) -> bytes:
    return _transform(data, offsets, -1)


def encode_text(text: str, *, offsets: bytes) -> str:
    return windows_text(encode_bytes(windows_bytes(text), offsets=offsets))


def decode_text(text: str, *, offsets: bytes) -> str:
    return windows_text(decode_bytes(windows_bytes(text), offsets=offsets))
