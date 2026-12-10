#!/bin/sh
# Starts the emulators, seeds them and keeps them running until the container stops.
set -e
cd /demo
exec firebase emulators:exec --ui --project demo-local-bazaar \
  'node seed/seed_emulator.mjs && echo "" && echo "Rider app: http://localhost:8602  (rider@example.com / demo1234)" && echo "Emulator UI: http://localhost:4000" && tail -f /dev/null'
