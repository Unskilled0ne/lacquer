#!/usr/bin/env bash
# Run the lacquer template-autoescaping proof in a pinned Python image against the
# real Jinja2 engine.
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1
docker run --rm -v "$PWD":/w -w /w python:3.12-slim sh -c \
  "pip install -q --no-cache-dir -r requirements.txt && python3 -I tests/test_lacquer.py"
