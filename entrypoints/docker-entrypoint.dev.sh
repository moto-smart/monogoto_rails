#!/bin/bash
set -e

# Remove stale Puma PID to avoid boot errors on restart
rm -f /rails/tmp/pids/server.pid

# Prepare DB: creates if missing, runs pending migrations
bundle exec rails db:prepare

exec "$@"
