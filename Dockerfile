FROM runpod/worker-comfyui:5.10.0-base

# Names match ckpt_name / model_name in the client's workflows.
ADD --checksum=sha256:735cf3fefcbdc4f7817f53247e38b836ffd27c7641af6d8daa21d245242cb4bd \
    https://huggingface.co/OnomaAIResearch/Illustrious-XL-v1.0/resolve/89d625482edf06d545b740265482f5c8fb2cadb0/Illustrious-XL-v1.0.safetensors \
    /comfyui/models/checkpoints/illustrious-xl.safetensors

ADD --checksum=sha256:f872d837d3c90ed2e05227bed711af5671a6fd1c9f7d7e91c911a61f155e99da \
    https://github.com/xinntao/Real-ESRGAN/releases/download/v0.2.2.4/RealESRGAN_x4plus_anime_6B.pth \
    /comfyui/models/upscale_models/RealESRGAN_x4plus_anime_6B.pth
