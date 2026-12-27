#!/bin/sh
set -e
python /app/manage.py collectstatic --noinput
exec gunicorn config.wsgi -w 4 -b 0.0.0.0:8000 --chdir=/app
