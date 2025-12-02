#!/bin/bash
# Unminify a Claude Code cli.js file using webcrack
# Usage: ./unminify.sh <version>

set -e
version="${1:?Usage: ./unminify.sh <version>}"

# Find cli.mjs or cli.js in the version directory
input=$(find "./versions/$version" -maxdepth 1 -name "cli.mjs" -o -name "cli.js" | head -n 1)

if [ -z "$input" ]; then
  echo "Error: No cli.mjs or cli.js found in ./versions/$version/"
  exit 1
fi

npx -y webcrack --no-unpack "$input" > "$input.tmp" && mv "$input.tmp" "$input"
echo "Done: $input"
