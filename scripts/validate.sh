#!/bin/bash

# Quick sanity check that a specific version's cli.[m]js still works

set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: $0 <version>" >&2
  echo "Example: $0 2.0.9" >&2
  exit 1
fi

version="$1"
cli_path="versions/$version/cli.js"

if [ ! -f "$cli_path" ]; then
  cli_path="versions/$version/cli.mjs"
  if [ ! -f "$cli_path" ]; then
    echo "Error: cli.js or cli.mjs not found for version '$version' in 'versions/$version/'" >&2
    exit 1
  fi
fi

result=$(node "$cli_path" -p "what is 8 + 8; only return the result" || true)

# Normalize result by stripping all whitespace so we can compare exactly
clean_result=$(printf '%s' "$result" | tr -d '[:space:]')

if [ "$clean_result" = "16" ]; then
  echo "✓ PASS ($version)"
  echo "Result: $result"
  exit 0
else
  echo "✗ FAIL ($version)"
  echo "Result: $result"
  exit 1
fi
