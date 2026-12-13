#!/bin/bash

CONTAINER="self-healing-app"

while true; do
    if docker inspect "$CONTAINER" >/dev/null 2>&1; then

        STATE=$(docker inspect --format='{{.State.Status}}' "$CONTAINER")
        HEALTH=$(docker inspect --format='{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' "$CONTAINER")

        if [ "$STATE" != "running" ]; then
            logger -t self-healing "Container stopped. Attempting recovery."
            docker start "$CONTAINER" || logger -t self-healing "Recovery failed."

        elif [ "$HEALTH" = "unhealthy" ]; then
            logger -t self-healing "Unhealthy container. Restarting."
            docker restart --time 10 "$CONTAINER" || logger -t self-healing "Restart failed."
        fi
    fi

    sleep 15
done
