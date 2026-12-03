#!/usr/bin/env sh
set -eu
cd "$(dirname "$0")/.."
violations=$(
  grep -rl 'package:http' lib/ | grep -v -e /core/api/ -e '_repository\.dart$' || :
  grep -rl -e 'package:flutter/material' -e 'package:material_ui/' lib/ | grep -e '_model\.dart$' -e '_repository\.dart$' -e /core/api/ || :
)
if [ -n "$violations" ]; then
  printf '%s\n' "$violations"
  exit 1
fi
