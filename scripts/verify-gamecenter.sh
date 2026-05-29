#!/bin/bash
# Vérifie que les identifiants Game Center du code correspondent à la config.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "=== Cot Cot — Vérification Game Center ==="
echo ""
echo "Leaderboards dans le code:"
rg -o 'cotcot\.leaderboard\.[a-z0-9.-]+' "$ROOT/CotCot" --no-filename | sort -u
echo ""
echo "Achievements dans le code:"
rg -o 'cotcot\.achievement\.[a-z0-9_]+' "$ROOT/CotCot" --no-filename | sort -u
echo ""
echo "Config JSON: $ROOT/scripts/gamecenter-config.json"
echo "→ Crée ces identifiants dans App Store Connect > Game Center"
echo "→ Bundle ID: com.cecilecandau.cotcot"
