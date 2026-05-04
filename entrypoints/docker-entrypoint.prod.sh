#!/bin/bash
set -e

rm -f /rails/tmp/pids/server.pid

# Run only pending migrations — never destructive
bundle exec rails db:migrate

exec "$@"
