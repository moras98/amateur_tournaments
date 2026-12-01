#!/usr/bin/env bash
# Store-ready App Bundle with the real Supabase backend baked in.
#
#   1. cp .release.env.example .release.env   (once) and fill it in
#   2. ./scripts/build-release.sh
#
# Output: build/app/outputs/bundle/release/app-release.aab
# SKIP_TESTS=1 ./scripts/build-release.sh   skips the test gate (not for store).
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ ! -f .release.env ]]; then
  echo "error: .release.env missing — copy .release.env.example and fill it in." >&2
  exit 1
fi
set -a
# shellcheck disable=SC1091
source .release.env
set +a

if [[ -z "${SUPABASE_URL:-}" || -z "${SUPABASE_ANON_KEY:-}" || "$SUPABASE_ANON_KEY" == "<anon key>" ]]; then
  echo "error: SUPABASE_URL / SUPABASE_ANON_KEY not filled in .release.env." >&2
  exit 1
fi

# Los tiles de OSM son de la fundacion: sin SLA y con uso liviano. Para
# publicar se usa Thunderforest (150k tiles/mes gratis, uso comercial
# permitido). Sin key el build sale igual, pero apuntando a OSM.
TILE_PROVIDER="${TILE_PROVIDER:-osm}"
if [[ "$TILE_PROVIDER" == "thunderforest" && -z "${THUNDERFOREST_KEY:-}" ]]; then
  echo "error: TILE_PROVIDER=thunderforest pero THUNDERFOREST_KEY vacío en .release.env." >&2
  exit 1
fi

if [[ ! -f android/key.properties ]]; then
  echo "error: android/key.properties missing — the store build must be upload-key signed." >&2
  exit 1
fi

# Resolve Flutter from PATH so the script also runs on CI or another machine.
# Override with FLUTTER=/path/to/flutter when needed.
FLUTTER="${FLUTTER:-$(command -v flutter || true)}"
if [[ -z "$FLUTTER" ]]; then
  echo "error: flutter not found in PATH (set FLUTTER=/path/to/flutter)." >&2
  exit 1
fi

APP_VERSION=$(awk '/^version:/ {print $2; exit}' pubspec.yaml)

"$FLUTTER" gen-l10n

if [[ "${SKIP_TESTS:-0}" != "1" ]]; then
  "$FLUTTER" test
fi

"$FLUTTER" build appbundle --release \
  --dart-define=SUPABASE_URL="$SUPABASE_URL" \
  --dart-define=SUPABASE_ANON_KEY="$SUPABASE_ANON_KEY" \
  --dart-define=APP_RELEASE="$APP_VERSION" \
  --dart-define=SENTRY_DSN="${SENTRY_DSN:-}" \
  --dart-define=SENTRY_ENVIRONMENT="${SENTRY_ENVIRONMENT:-production}" \
  --dart-define=ENABLE_OAUTH="${ENABLE_OAUTH:-false}" \
  --dart-define=TILE_PROVIDER="$TILE_PROVIDER" \
  --dart-define=THUNDERFOREST_KEY="${THUNDERFOREST_KEY:-}" \
  --dart-define=GEOCODER_URL="${GEOCODER_URL:-https://nominatim.openstreetmap.org/reverse}" \
  --dart-define=TILE_URL_TEMPLATE="${TILE_URL_TEMPLATE:-}" \
  --dart-define=TILE_ATTRIBUTION="${TILE_ATTRIBUTION:-© OpenStreetMap contributors}" \
  --dart-define=TILE_FRESH_DAYS="${TILE_FRESH_DAYS:-30}"

AAB=build/app/outputs/bundle/release/app-release.aab
echo
echo "Built: $AAB ($(du -h "$AAB" | cut -f1))"
echo "Signer:"
keytool -printcert -jarfile "$AAB" | head -4
if [[ ! -f android/app/google-services.json ]]; then
  echo
  echo "NOTE: sin android/app/google-services.json no hay push con la app"
  echo "cerrada (Realtime y el badge siguen funcionando). Ver docs/NOTIFICATIONS.md."
fi
echo
echo "IMPORTANT: back up ~/upload-keystore.jks AND the password in"
echo "android/key.properties (password manager) — losing both means asking"
echo "Google for an upload-key reset."
