"""Generate or consume benign wire fixtures with the installed production packages."""

import base64
import io
import json
import sys
from pathlib import Path

import jwt
from celery import Celery
from django.conf import settings
from django.core import signing
from django.core.files.uploadhandler import MemoryFileUploadHandler
from django.http.multipartparser import MultiPartParser
from django.utils.http import urlsafe_base64_decode, urlsafe_base64_encode
from kombu.serialization import dumps, loads
from kombu.transport.virtual.base import Base64

KEY = "local-compatibility-fixture-key-0123456789"
settings.configure(SECRET_KEY=KEY, DEFAULT_CHARSET="utf-8")
CONTENT = bytes(range(256)) * 1024 + b"!"
CLAIMS = {"sub": "revista", "name": "edição"}
app = Celery("compat", broker="memory://", backend="cache+memory://")


def produce():
    message = app.amqp.as_task_v2("sample-id", "assets_manager.tasks.add_asset",
                                  args=(CONTENT, "example.bin", "bin", "{}", "revista"))
    content_type, encoding, payload = dumps(message.body, serializer="json")
    return {
        "jwt": jwt.encode(CLAIMS, KEY, algorithm="HS256"),
        "signed": signing.dumps(CLAIMS),
        "compressed": signing.dumps(["revista"] * 100, compress=True),
        "uid": urlsafe_base64_encode(b"\xfb\xff"),
        "transport": Base64().encode(payload),
        "content_type": content_type,
        "encoding": encoding,
    }


def check_upload(transfer):
    body = io.BytesIO()
    for heading, data in [
        (b'name="sample"', b"revista"),
        (b'name="asset"; filename="example.bin"', CONTENT),
    ]:
        body.write(b"--sample-boundary\r\nContent-Disposition: form-data; " + heading + b"\r\n")
        if transfer:
            body.write(b"Content-Transfer-Encoding: base64\r\n")
            data = base64.encodebytes(data).replace(b"\n", b"\r\n")
        body.write(b"\r\n" + data + b"\r\n")
    body.write(b"--sample-boundary--\r\n")
    meta = {"CONTENT_TYPE": "multipart/form-data; boundary=sample-boundary",
            "CONTENT_LENGTH": str(body.tell())}
    body.seek(0)
    fields, files = MultiPartParser(meta, body, [MemoryFileUploadHandler()]).parse()
    with files["asset"] as uploaded:
        assert uploaded.read() == CONTENT
    assert fields["sample"] == "revista"


def consume(fixture):
    assert jwt.decode(fixture["jwt"], KEY, algorithms=["HS256"]) == CLAIMS
    assert signing.loads(fixture["signed"]) == CLAIMS
    assert signing.loads(fixture["compressed"]) == ["revista"] * 100
    assert urlsafe_base64_decode(fixture["uid"]) == b"\xfb\xff"
    for n in range(8):
        data = bytes(range(n))
        for wire in (base64.urlsafe_b64encode(data), base64.urlsafe_b64encode(data).rstrip(b"=")):
            assert urlsafe_base64_decode(wire.decode()) == data
    payload = Base64().decode(fixture["transport"])
    args, kwargs, _ = loads(payload, fixture["content_type"], fixture["encoding"])
    assert args == [CONTENT, "example.bin", "bin", "{}", "revista"] and kwargs == {}
    check_upload(transfer=True)
    check_upload(transfer=False)


if __name__ == "__main__":
    mode, path = sys.argv[1:]
    if mode == "produce":
        Path(path).write_text(json.dumps(produce()))
    elif mode == "consume":
        consume(json.loads(Path(path).read_text()))
        print("OK", path)
    else:
        raise ValueError(mode)
