"""Base64url decoding for Django and PyJWT in the opac_ssm runtime."""

import base64
import binascii


def decode_url_token(data: bytes) -> bytes:
    if b"+" in data or b"/" in data:
        raise binascii.Error("Expected the URL-safe Base64 alphabet")
    padded = data + b"=" * (-len(data) % 4)
    return base64.b64decode(padded, altchars=b"-_", validate=True)
