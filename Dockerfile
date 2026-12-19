FROM runpod/worker-comfyui:5.10.0-base

# Names match ckpt_name / model_name in the client's workflows.
ADD --checksum=sha256:735cf3fefcbdc4f7817f53247e38b836ffd27c7641af6d8daa21d245242cb4bd \
    https://huggingface.co/OnomaAIResearch/Illustrious-XL-v1.0/resolve/89d625482edf06d545b740265482f5c8fb2cadb0/Illustrious-XL-v1.0.safetensors \
    /comfyui/models/checkpoints/illustrious-xl.safetensors

ADD --checksum=sha256:f872d837d3c90ed2e05227bed711af5671a6fd1c9f7d7e91c911a61f155e99da \
    https://github.com/xinntao/Real-ESRGAN/releases/download/v0.2.2.4/RealESRGAN_x4plus_anime_6B.pth \
    /comfyui/models/upscale_models/RealESRGAN_x4plus_anime_6B.pth

ADD --checksum=sha256:4496b36d48bfd7cfe4e5dbce3485db567bcefa2bef7238d290dbd45612125083 \
    https://huggingface.co/Lykon/dreamshaper-xl-v2-turbo/resolve/f70ad5bce436c640d23fc02cd0a6ccc787280b6e/DreamShaperXL_Turbo_v2_1.safetensors \
    /comfyui/models/checkpoints/dreamshaper-xl-turbo.safetensors

ADD --checksum=sha256:6a35a7855770ae9820a3c931d4964c3817b6d9e3c6f9c4dabb5b3a94e5643b80 \
    https://huggingface.co/SG161222/RealVisXL_V5.0/resolve/ac93e0dda1f6d448cae19bbfab8c5e720a5e48bc/RealVisXL_V5.0_fp16.safetensors \
    /comfyui/models/checkpoints/realvis-xl.safetensors

ADD --checksum=sha256:4fa0d38905f75ac06eb49a7951b426670021be3018265fd191d2125df9d682f1 \
    https://github.com/xinntao/Real-ESRGAN/releases/download/v0.1.0/RealESRGAN_x4plus.pth \
    /comfyui/models/upscale_models/RealESRGAN_x4plus.pth

ADD --checksum=sha256:717923c19b3f4bbf5250b728f1fa6b2cb72a33aed1d236ea9caf0e21ad943e5f \
    https://huggingface.co/Bingsu/adetailer/resolve/53cc19de382014514d9d4038601d261a7faa9b7b/face_yolov8m.pt \
    /comfyui/models/ultralytics/bbox/face_yolov8m.pt

# Face detection and repair (FaceDetailer). The marker file skips an unused 375 MB model.
RUN touch /comfyui/custom_nodes/skip_download_model \
    && comfy-node-install comfyui-impact-pack@9.6.1 comfyui-impact-subpack@1.3.6

# Fails the build if the nodes do not load, the detector cannot run, or torch was replaced.
COPY check_nodes.py /tmp/check_nodes.py
RUN python /tmp/check_nodes.py
