# trellis2-runpod

[TRELLIS.2](https://github.com/microsoft/TRELLIS.2) prebuilt for RunPod: one image in, textured `.glb` out.

Image: `ghcr.io/nodadyoushutup/trellis2-runpod:0.0.1`

## Deploy

| Setting | Value |
|---|---|
| Image | the one above |
| GPU | 24 GB minimum, 48 GB preferred; Ampere, Ada or Hopper (not Blackwell) |
| Volume | 60 GB at `/workspace` |
| Container disk | 30 GB |
| Ports | `22/tcp` |
| `HF_TOKEN` | a token whose account accepted the [RMBG-2.0](https://huggingface.co/briaai/RMBG-2.0) terms |
| `MAX_HOURS` | pod stops itself after this long (default 2) |

Model weights download on first boot to `/workspace` (log: `/workspace/weights.log`).

## Use

    trellis input.png out.glb                  # 1536_cascade, seed 42
    trellis input.png out.glb 1024_cascade 7

`trellis` waits for the weights if they are still downloading.

## Release

Push a tag such as `0.0.2`; GitHub Actions builds and publishes it.

## Licences

This repo's scripts are MIT. The image bundles third-party code under its own terms, including NVIDIA's
nvdiffrast and nvdiffrec, which are **non-commercial** licences (copies in `/opt/trellis/licenses`).
RMBG-2.0 is non-commercial and DINOv3 has Meta's licence; neither's weights are in the image.
