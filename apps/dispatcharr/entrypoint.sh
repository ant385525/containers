#!/usr/bin/env sh
# init directories we should have access to
mkdir -p \
    /data/db \
    /data/recordings \
    /data/uploads/m3us \
    /data/uploads/epgs \
    /data/m3us \
    /data/epgs \
    /data/plugins \
    /data/logos \

echo "RUNNING DJANGO MIGRATIONS..."
python3 manage.py migrate --noinput
echo "DJANGO MIGRATIONS COMPLETE\n"

# run starlette wrapper via daphne
exec gunicorn wrapper:application \
    -k uvicorn.workers.UvicornWorker \
    -w "32" \
    -b "0.0.0.0:${DISPATCHARR_PORT}" \
    --timeout 3600 \
    --graceful-timeout 30 \
    --keep-alive 75 \
    --max-requests 10000 --max-requests-jitter 1000 \
    --access-logfile - --error-logfile - \
    --forwarded-allow-ips="*"
