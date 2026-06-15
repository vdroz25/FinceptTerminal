#!/usr/bin/env bash
# Manual launcher for Fincept Terminal (Docker).
# Runs only when invoked. No restart policy, no auto-start.
set -euo pipefail

IMAGE="fincept-terminal:latest"
DISPLAY_VAL="${DISPLAY:-:1}"

if ! docker image inspect "$IMAGE" >/dev/null 2>&1; then
  echo "Image $IMAGE not found. Build it with:"
  echo "  cd \"$(dirname "$0")\" && docker build -t fincept-terminal:latest ."
  exit 1
fi

# Allow the local X server to accept connections from the container user.
# Best-effort: skip silently if xhost isn't available.
if command -v xhost >/dev/null 2>&1; then
  xhost +SI:localuser:root >/dev/null 2>&1 || true
fi

exec docker run --rm -it \
  --name fincept-terminal \
  --network host \
  -e DISPLAY="$DISPLAY_VAL" \
  -e QT_X11_NO_MITSHM=1 \
  -v /tmp/.X11-unix:/tmp/.X11-unix:rw \
  -v "${XAUTHORITY:-$HOME/.Xauthority}:/root/.Xauthority:ro" \
  "$IMAGE" "$@"
