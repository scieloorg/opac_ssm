from pathlib import Path

from django.core.management.base import BaseCommand, CommandError


class Command(BaseCommand):
    help = 'Generate Python bindings from the SSM protocol'

    def handle(self, *args, **options):
        try:
            from grpc_tools import protoc
        except ModuleNotFoundError as exc:
            raise CommandError("Generate bindings with the development image (Dockerfile-dev).") from exc

        root = Path(__file__).resolve().parents[3]
        status = protoc.main([
            'protoc', f'-I{root}', f'--python_out={root}',
            f'--grpc_python_out={root}', str(root / 'grpc_ssm/opac.proto'),
        ])
        if status:
            raise CommandError(f'protoc exited with status {status}')
