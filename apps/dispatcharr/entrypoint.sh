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
exec daphne \
    -b 0.0.0.0 -p "${DISPATCHARR_PORT}" \
    --proxy-headers \
    --http-timeout 86400 \
    --websocket_timeout -1 \
    --websocket_connect_timeout -1 \
    --ping-interval 25 \
    --ping-timeout 60 \
    wrapper:application
