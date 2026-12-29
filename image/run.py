"""trellis IMAGE [OUT.glb] [512|1024|1024_cascade|1536_cascade] [SEED]"""
import os, sys
os.environ["OPENCV_IO_ENABLE_OPENEXR"] = "1"
os.environ["PYTORCH_CUDA_ALLOC_CONF"] = "expandable_segments:True"
sys.path.insert(0, "/opt/trellis/TRELLIS.2")
from PIL import Image
import o_voxel
from trellis2.pipelines import Trellis2ImageTo3DPipeline
from transformers import DINOv3ViTModel

DINO = "/workspace/dinov3"
_load = DINOv3ViTModel.from_pretrained.__func__
DINOv3ViTModel.from_pretrained = classmethod(
    lambda cls, name, *a, **k: _load(cls, DINO if "dinov3" in name else name, *a, **k))

image, out = sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else "out.glb"
kind = sys.argv[3] if len(sys.argv) > 3 else "1536_cascade"
seed = int(sys.argv[4]) if len(sys.argv) > 4 else 42
pipe = Trellis2ImageTo3DPipeline.from_pretrained("microsoft/TRELLIS.2-4B")
pipe.cuda()
mesh = pipe.run(Image.open(image), seed=seed, pipeline_type=kind)[0]
mesh.simplify(16777216)
o_voxel.postprocess.to_glb(
    vertices=mesh.vertices, faces=mesh.faces, attr_volume=mesh.attrs, coords=mesh.coords,
    attr_layout=mesh.layout, voxel_size=mesh.voxel_size, aabb=[[-0.5] * 3, [0.5] * 3],
    decimation_target=1000000, texture_size=4096, remesh=True, remesh_band=1, remesh_project=0,
    verbose=True,
).export(out, extension_webp=False)
print("saved", out)
