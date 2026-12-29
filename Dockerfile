# TRELLIS.2 prebuilt for RunPod. Code and CUDA extensions are baked in; model weights download on first boot.
FROM runpod/pytorch:2.4.0-py3.11-cuda12.4.1-devel-ubuntu22.04

ARG TRELLIS_REF=75fbf0183001ed9876c8dbb35de6b68552ee08bd
ARG NVDIFFRAST_REF=253ac4fcea7de5f396371124af597e6cc957bfae
ARG NVDIFFREC_REF=b296927cc7fd01c2ac1087c8065c4d7248f72da4
ARG CUMESH_REF=12289e1062f0603f2f0d0771b02e1395d247f26f
ARG FLEXGEMM_REF=6dd94a859c26ee8246888502eada3dd8ad85532e

# /opt, not /workspace: RunPod mounts the volume over /workspace.
ENV HOME_T=/opt/trellis VENV=/opt/trellis/venv UV_LINK_MODE=copy

RUN apt-get update -qq && apt-get install -y -qq --no-install-recommends libjpeg-dev git >/dev/null \
    && rm -rf /var/lib/apt/lists/*

RUN python3.11 -m venv $VENV \
    && $VENV/bin/pip install -q --no-cache-dir --upgrade pip wheel setuptools uv \
    && . $VENV/bin/activate \
    && uv pip install -q --no-cache torch==2.6.0 torchvision==0.21.0 --index-url https://download.pytorch.org/whl/cu124 \
    && uv pip install -q --no-cache xformers==0.0.29.post3 --index-url https://download.pytorch.org/whl/cu124 \
    && uv pip install -q --no-cache imageio imageio-ffmpeg tqdm easydict opencv-python-headless ninja trimesh \
       "transformers==4.57.*" gradio==6.0.1 tensorboard pandas lpips zstandard kornia timm pillow psutil \
       git+https://github.com/EasternJournalist/utils3d.git@9a4eb15e4021b67b12c460c7057d642626897ec8

# No GPU on the build machine, so name the CUDA targets: Ampere, Ada and Hopper.
RUN set -e; . $VENV/bin/activate; mkdir -p /tmp/ext; \
    export FORCE_CUDA=1 TORCH_CUDA_ARCH_LIST="8.0;8.6;8.9;9.0" MAX_JOBS=4; \
    fetch() { git init -q "$1" && git -C "$1" fetch -q --depth 1 "$2" "$3" && git -C "$1" checkout -q FETCH_HEAD \
              && git -C "$1" submodule update -q --init --recursive --depth 1; }; \
    fetch $HOME_T/TRELLIS.2 https://github.com/microsoft/TRELLIS.2.git $TRELLIS_REF; \
    fetch /tmp/ext/nvdiffrast https://github.com/NVlabs/nvdiffrast.git $NVDIFFRAST_REF; \
    fetch /tmp/ext/nvdiffrec https://github.com/JeffreyXiang/nvdiffrec.git $NVDIFFREC_REF; \
    fetch /tmp/ext/CuMesh https://github.com/JeffreyXiang/CuMesh.git $CUMESH_REF; \
    fetch /tmp/ext/FlexGEMM https://github.com/JeffreyXiang/FlexGEMM.git $FLEXGEMM_REF; \
    cp -r $HOME_T/TRELLIS.2/o-voxel /tmp/ext/o-voxel; \
    for ext in nvdiffrast nvdiffrec CuMesh FlexGEMM o-voxel; do \
      echo "== building $ext"; uv pip install --no-cache /tmp/ext/$ext --no-build-isolation; \
      mkdir -p $HOME_T/licenses/$ext; cp /tmp/ext/$ext/LICENSE* $HOME_T/licenses/$ext/ 2>/dev/null || true; \
    done; \
    rm -rf /tmp/ext $HOME_T/TRELLIS.2/.git

COPY image/run.py image/fetch_weights.sh image/start.sh $HOME_T/
COPY image/trellis /usr/local/bin/trellis
RUN chmod +x /usr/local/bin/trellis $HOME_T/*.sh

CMD ["/opt/trellis/start.sh"]
