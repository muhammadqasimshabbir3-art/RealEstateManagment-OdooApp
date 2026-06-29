#!/bin/env bash

PORT=8069

echo "Checking if port $PORT is in use..."

PIDS=$(lsof -ti :$PORT)

if [ -n "$PIDS" ]; then
  echo "Port $PORT is in use by PID(s): $PIDS"

  for PID in $PIDS; do
    if ps -p "$PID" > /dev/null 2>&1; then
      CMD=$(ps -p "$PID" -o comm=)
      if [[ "$CMD" == *python* ]]; then
        echo "Killing Python process (PID $PID)..."
        kill -9 "$PID"
      else
        echo "PID $PID is not Python ($CMD). Skipping."
      fi
    fi
  done

  sleep 1
else
  echo "Port $PORT is free."
fi

echo "Starting Odoo..."

python3 odoo-bin \
  -d odoodb1 \
  --dev=all \
  --addons-path=custom,addons \
  -u custom_pos,mobile_app \
  --without-demo=WITHOUT_DEMO