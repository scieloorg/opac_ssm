import hashlib
from tempfile import TemporaryDirectory

from django.test import TestCase, override_settings
from kombu.serialization import dumps, loads

from assets_manager import tasks
from assets_manager.models import Asset


class AssetTaskTests(TestCase):
    def test_bucket_task_result_uses_celery_json_serializer(self):
        result = tasks.add_bucket('revista')
        content_type, encoding, payload = dumps(result, serializer='json')
        self.assertEqual(loads(payload, content_type, encoding), ['revista', True])
        self.assertEqual(tasks.add_bucket('revista'), ('revista', False))

    def test_upload_preserves_task_uuid_bytes_and_metadata(self):
        content = b'\x00\xffarquivo'
        with TemporaryDirectory() as media, override_settings(MEDIA_ROOT=media):
            result = tasks.add_asset.apply(
                args=(content, 'amostra.bin', 'bin', '{"pid":"123"}', 'revista'),
                throw=True,
            )
            asset = Asset.objects.get(uuid=result.id)
            self.assertEqual(result.get(), result.id)
            self.assertEqual(asset.metadata, {'pid': '123'})
            self.assertEqual(asset.bucket.name, 'revista')
            self.assertEqual(asset.checksum, hashlib.sha256(content).hexdigest())
            with asset.file.open('rb') as stored:
                self.assertEqual(stored.read(), content)
