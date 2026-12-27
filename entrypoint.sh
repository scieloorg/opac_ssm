#!/bin/sh
set -eu
export REDIS_URL="${REDIS_URL:-redis://redis:6379}"
export CELERY_BROKER_URL="${CELERY_BROKER_URL:-${REDIS_URL}}"
if [ -z "${DATABASE_URL:-}" ]; then
    DATABASE_URL=$(python - <<'PY'
import os
from urllib.parse import quote

env = os.environ
user = env.get('POSTGRES_USER', 'postgres')
host = env.get('PGBOUNCER_HOST') or env.get('POSTGRES_HOST', 'postgres')
port = env.get('PGBOUNCER_PORT') or env.get('POSTGRES_PORT', '5432')
password = quote(env.get('POSTGRES_PASSWORD', ''), safe='')
database = quote(env.get('POSTGRES_DB', user), safe='')
print(f'postgresql://{quote(user, safe="")}:{password}@{host}:{port}/{database}')
PY
)
    export DATABASE_URL
fi
until python -c 'import os, psycopg2; psycopg2.connect(os.environ["DATABASE_URL"], connect_timeout=3).close()' 2>/dev/null; do
    echo "Waiting for PostgreSQL" >&2
    sleep 1
done
exec "$@"
