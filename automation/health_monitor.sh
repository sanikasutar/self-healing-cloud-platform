#!/bin/bash

CONTAINER="self-healing-app"

while true; do
    if docker inspect "$CONTAINER" >/dev/null 2>&1; then

        STATUS=$(docker inspect \
          --format='{{.State.Health.Status}}' "$CONTAINER")

        if [ "$STATUS" = "unhealthy" ]; then
            logger -t self-healing "Unhealthy container detected. Restarting..."

            docker restart --time 10 "$CONTAINER"

            logger -t self-healing "Recovery attempt completed."
            sleep 60
        fi
    fi

    sleep 15
done
