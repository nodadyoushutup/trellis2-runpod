#!/usr/bin/env bash
# Auto-stop, start fetching weights, then hand over to RunPod's own start script (sshd etc).
(sleep "${MAX_HOURS:-2}h"; runpodctl stop pod "$RUNPOD_POD_ID") &
mkdir -p /workspace
/opt/trellis/fetch_weights.sh > /workspace/weights.log 2>&1 &
exec /start.sh
