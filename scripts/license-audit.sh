#!/bin/bash
# license-audit.sh — Zero-dependency license audit for npm projects
# Uses only pnpm, jq, find, and grep
set -euo pipefail

BLOCKED="GPL\|AGPL\|SSPL"
EXIT_CODE=0

echo "── License audit ──"
PROBLEMS=$(pnpm licenses list --prod 2>/dev/null | grep -iE "$BLOCKED" || true)
if [ -n "$PROBLEMS" ]; then
  echo "Copyleft licenses found:"
  echo "$PROBLEMS"
  EXIT_CODE=1
else
  echo "No copyleft licenses found."
fi

echo ""
echo "── Missing licenses ──"
MISSING=$(find node_modules -maxdepth 2 -name "package.json" -exec \
  jq -r 'select(.license == null or .license == "" or .license == "UNLICENSED") | .name' {} \; 2>/dev/null || true)
if [ -n "$MISSING" ]; then
  echo "Packages with no license:"
  echo "$MISSING"
  EXIT_CODE=1
else
  echo "All packages have license fields."
fi

echo ""
echo "── WASM binaries ──"
WASM=$(find node_modules -name "*.wasm" 2>/dev/null || true)
if [ -n "$WASM" ]; then
  echo "Found (verify source licenses manually):"
  echo "$WASM"
else
  echo "No WASM binaries found."
fi

echo ""
echo "── Postinstall scripts ──"
POSTINSTALL=$(find node_modules -maxdepth 2 -name "package.json" -exec \
  jq -r 'select(.scripts.postinstall != null) | "\(.name): \(.scripts.postinstall)"' {} \; 2>/dev/null || true)
if [ -n "$POSTINSTALL" ]; then
  echo "Packages with postinstall:"
  echo "$POSTINSTALL"
else
  echo "No postinstall scripts found."
fi

echo ""
if [ "$EXIT_CODE" -eq 0 ]; then
  echo "All checks passed."
else
  echo "Issues found. Review the output above."
fi

exit $EXIT_CODE
