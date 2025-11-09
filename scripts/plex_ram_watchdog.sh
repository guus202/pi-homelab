#!/bin/bash
# Plex RAM watchdog - stopt Plex als er te weinig geheugen is

THRESHOLD=300  # minimum vrij geheugen in MB
LOGFILE="/var/log/plex_watchdog.log"

while true; do
  FREE=$(free -m | awk '/Mem:/ {print $7}')
  ACTIVE=$(docker ps --filter "name=plex" --format "{{.Names}}")

  if [ "$FREE" -lt "$THRESHOLD" ]; then
    if [ -n "$ACTIVE" ]; then
      PLAYING=$(docker exec plex pgrep -f "Plex Transcoder")
      if [ -z "$PLAYING" ]; then
        echo "$(date): Low memory ($FREE MB) - stopping Plex" >> "$LOGFILE"
        docker stop plex
      fi
    fi
  fi

  sleep 30
done
