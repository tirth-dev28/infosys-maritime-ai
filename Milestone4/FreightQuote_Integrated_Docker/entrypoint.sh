#!/bin/sh
set -eu
# A requested mode is retained; AUTO is resolved against exposed GPU and container memory.
export AI_MODE="${AI_MODE:-AUTO}"
if [ "$(printf '%s' "$AI_MODE" | tr '[:lower:]' '[:upper:]')" = AUTO ]; then
  # Python rechecks CUDA and the selected backend after startup; do not mistake an Apple GPU for NVIDIA.
  echo "AI mode AUTO: hardware selection follows container-visible CUDA and RAM."
  echo "Hardware preflight: $(python /app/app/hardware_mode.py)"
fi
exec "$@"
