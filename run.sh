#!/usr/bin/env bash
set -euo pipefail
PORT="${1:-8080}"
swipl -q -s src/prolog/server.pl -- "$PORT"
