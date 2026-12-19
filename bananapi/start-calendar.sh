#!/bin/bash

BASE_URL="${KIOSK_URL:-http://dashboard.woolfy.internal/display}"
ENV_FILE="/home/kiosk/.config/woodashboard-kiosk.env"

if [[ -z "${KIOSK_USER:-}" || -z "${KIOSK_PASSWORD:-}" ]] && [[ -r "$ENV_FILE" ]]; then
    # shellcheck disable=SC1090
    . "$ENV_FILE"
fi

URL="$BASE_URL"
if [[ -n "${KIOSK_USER:-}" && -n "${KIOSK_PASSWORD:-}" ]]; then
    KIOSK_CREDENTIALS=$(printf '%s:%s' "$KIOSK_USER" "$KIOSK_PASSWORD" | base64 -w0 | tr '+/' '-_' | tr -d '=')
    URL="${BASE_URL}#kiosk=${KIOSK_CREDENTIALS}"
fi

DISPLAY=:0 XAUTHORITY=/home/kiosk/.Xauthority unclutter -idle 1 -root &

# Wait for the dashboard to be reachable (Wi-Fi/DNS may come up after X starts).
if command -v curl >/dev/null 2>&1; then
    until curl -fsS --max-time 5 -o /dev/null "$BASE_URL"; do
        sleep 2
    done
fi

while true; do
    DISPLAY=:0 XAUTHORITY=/home/kiosk/.Xauthority chromium \
        --kiosk \
        --no-first-run \
        --user-data-dir=/home/kiosk/.config/chromium \
        --disable-gpu \
        --use-gl=angle \
        --use-angle=swiftshader \
        --enable-unsafe-swiftshader \
        --disable-gpu-sandbox \
        "$URL"

    sleep 3
done
