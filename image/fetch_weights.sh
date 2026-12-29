#!/usr/bin/env bash
# Downloads model weights to the volume once. Safe to re-run.
set -euo pipefail
export HF_HOME=/workspace/hf
W=/workspace
rm -f $W/.weights-failed
trap 'touch $W/.weights-failed' ERR
# DINOv3 from Meta's ModelScope copy (no access request). Meta's DINOv3 licence applies.
M=https://www.modelscope.cn/models/facebook/dinov3-vitl16-pretrain-lvd1689m/resolve/master
mkdir -p $W/dinov3
for f in config.json preprocessor_config.json model.safetensors; do
  [ -s $W/dinov3/$f ] || { curl -fsSL --retry 3 -o $W/dinov3/$f.part $M/$f && mv $W/dinov3/$f.part $W/dinov3/$f; }
done
/opt/trellis/venv/bin/python - <<'PY'
from huggingface_hub import snapshot_download as get
get("microsoft/TRELLIS.2-4B")
get("briaai/RMBG-2.0", allow_patterns=["*.json", "*.py", "model.safetensors"])
PY
touch $W/.weights-ready
echo "WEIGHTS READY"
