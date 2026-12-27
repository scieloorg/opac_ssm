#!/opt/venv/bin/python
import os
import subprocess
import sys
import time
from urllib.parse import quote

import psycopg2


def configure_connection():
    env = os.environ
    env["REDIS_URL"] = env.get("REDIS_URL") or "redis://redis:6379"
    env["CELERY_BROKER_URL"] = env.get("CELERY_BROKER_URL") or env["REDIS_URL"]
    if not env.get("DATABASE_URL"):
        user = env.get("POSTGRES_USER", "postgres")
        database = quote(env.get("POSTGRES_DB", user), safe="")
        password = quote(env.get("POSTGRES_PASSWORD", ""), safe="")
        host = env.get("PGBOUNCER_HOST") or env.get("POSTGRES_HOST", "postgres")
        port = env.get("PGBOUNCER_PORT") or env.get("POSTGRES_PORT", "5432")
        env["DATABASE_URL"] = f"postgresql://{quote(user, safe='')}:{password}@{host}:{port}/{database}"
    while True:
        try:
            psycopg2.connect(env["DATABASE_URL"], connect_timeout=3).close()
            return
        except psycopg2.OperationalError:
            print("Waiting for PostgreSQL", file=sys.stderr, flush=True)
            time.sleep(1)


if __name__ == "__main__":
    # Retain the public command paths used by Compose and existing deployments.
    command = sys.argv[1:]
    if sys.argv[0].endswith("/gunicorn.sh"):
        subprocess.run([sys.executable, "/app/manage.py", "collectstatic", "--noinput"], check=True)
        command = ["gunicorn", "config.wsgi", "-w", "4", "-b", "0.0.0.0:8000", "--chdir=/app", *command]
    elif sys.argv[0].endswith("/start-grpc.sh"):
        command = [sys.executable, "/app/manage.py", "grpc_server", *command]
    else:
        configure_connection()
    if not command:
        sys.exit("Missing service command")
    os.execvp(command[0], command)
