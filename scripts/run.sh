#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ $# -gt 1 ]]; then
  echo "usage: $0 [--dev|--prod]" >&2
  exit 2
fi
case "${1:---dev}" in
  --dev|dev) APP_NAME="OkBrainMacOSAgent-Dev" ;;
  --prod|prod) APP_NAME="OkBrainMacOSAgent" ;;
  *)
    echo "usage: $0 [--dev|--prod]" >&2
    exit 2
    ;;
esac

"$ROOT_DIR/scripts/build.sh" "${1:---dev}"
/usr/bin/open "$ROOT_DIR/dist/$APP_NAME.app"
