FROM runpod/worker-comfyui:5.10.0-base

# Face detection and repair (FaceDetailer). comfy-node-install puts dependencies into
# /comfyui/.venv, but the worker runs ComfyUI from /opt/venv, so install them there directly.
ADD --checksum=sha256:717923c19b3f4bbf5250b728f1fa6b2cb72a33aed1d236ea9caf0e21ad943e5f \
    https://huggingface.co/Bingsu/adetailer/resolve/53cc19de382014514d9d4038601d261a7faa9b7b/face_yolov8m.pt \
    /comfyui/models/ultralytics/bbox/face_yolov8m.pt

ADD --checksum=sha256:70b540063fbc385736d8258970744a4afbc4cbf7932134bae3b24cdadeadec06 \
    https://huggingface.co/Bingsu/adetailer/resolve/53cc19de382014514d9d4038601d261a7faa9b7b/hand_yolov8s.pt \
    /comfyui/models/ultralytics/bbox/hand_yolov8s.pt
RUN cd /comfyui/custom_nodes \
    && git clone -q https://github.com/ltdrdata/ComfyUI-Impact-Pack comfyui-impact-pack \
    && git -C comfyui-impact-pack checkout -q cefd6ec120317b39b02d7ee441dca09b431014a7 \
    && git clone -q https://github.com/ltdrdata/ComfyUI-Impact-Subpack comfyui-impact-subpack \
    && git -C comfyui-impact-subpack checkout -q b4bf952cde06df01eb3deff27d6dc6a9fc9d464a \
    && VIRTUAL_ENV=/opt/venv uv pip install \
        -r comfyui-impact-pack/requirements.txt -r comfyui-impact-subpack/requirements.txt \
        "torch==2.11.0" "torchvision==0.26.0" "transformers<5" "huggingface-hub<1.0" \
        "opencv-python<5" "opencv-python-headless<5"

# Fails the build if the nodes do not load, the detector cannot run, or torch was replaced.
# Runs before the large downloads so that a problem shows up early.
COPY check_nodes.py /tmp/check_nodes.py
RUN /opt/venv/bin/python /tmp/check_nodes.py

# Names match models.json and the workflows in the client.
ADD --checksum=sha256:a70580f0213e67967ee9c95f05bb400e8fb08307e017a924bf3441223e023d1f \
    https://huggingface.co/circlestone-labs/Anima/resolve/1bb9a04f43992ebb2ad28bcdb79bf14fc6ddf101/split_files/vae/qwen_image_vae.safetensors \
    /comfyui/models/vae/qwen_image_vae.safetensors

ADD --checksum=sha256:6a35a7855770ae9820a3c931d4964c3817b6d9e3c6f9c4dabb5b3a94e5643b80 \
    https://huggingface.co/SG161222/RealVisXL_V5.0/resolve/ac93e0dda1f6d448cae19bbfab8c5e720a5e48bc/RealVisXL_V5.0_fp16.safetensors \
    /comfyui/models/checkpoints/realvis-xl.safetensors

ADD --checksum=sha256:988660ccfd683913b12d76a533602a12c25ad8e9a9b2d8c0fa80414ced6d15a5 \
    https://civitai.com/api/download/models/268085?fileId=209113 \
    /comfyui/models/checkpoints/triple-headed-monkeys-xl.safetensors

ADD --checksum=sha256:4fa0d38905f75ac06eb49a7951b426670021be3018265fd191d2125df9d682f1 \
    https://github.com/xinntao/Real-ESRGAN/releases/download/v0.1.0/RealESRGAN_x4plus.pth \
    /comfyui/models/upscale_models/RealESRGAN_x4plus.pth

ADD --checksum=sha256:a5812231fc936b42af08a5edba784195495d303d5b3248c24489ef0c4021fe01 \
    https://huggingface.co/uwg/upscaler/resolve/main/ESRGAN/4x-UltraSharp.pth \
    /comfyui/models/upscale_models/4x-UltraSharp.pth

# SDXL detail and film-grain LoRAs (Detail Tweaker XL, FilmGrain.Redmond).
ADD --checksum=sha256:0d9bd1b873a7863e128b4672e3e245838858f71469a3cec58123c16c06f83bd7 \
    https://civitai.com/api/download/models/135867?fileId=99264 \
    /comfyui/models/loras/add-detail-xl.safetensors

ADD --checksum=sha256:1a49e40a374321e27f74b18139941107120eb43c95c0923cc204b9be675fade4 \
    https://civitai.com/api/download/models/263072?fileId=204606 \
    /comfyui/models/loras/film-grain-redmond.safetensors

# Z-Image (6B, Apache 2.0): natural-language prompts, strong composition and detail. Turbo for general scenes
# and photos, Z-Anime Base as the anime fine-tune. Both share the text encoder and the VAE.
ADD --checksum=sha256:2407613050b809ffdff18a4ac99af83ea6b95443ecebdf80e064a79c825574a6 \
    https://huggingface.co/Comfy-Org/z_image_turbo/resolve/6fc90a3b1b653e935a0d175e260736de25b84df5/split_files/diffusion_models/z_image_turbo_bf16.safetensors \
    /comfyui/models/diffusion_models/z_image_turbo_bf16.safetensors

ADD --checksum=sha256:3012b73377b234d47b932809a9ed596fb57fd57f901dd71c0ecb13d835463518 \
    https://huggingface.co/SeeSee21/Z-Anime/resolve/5ae02cc517391bc391363803f828f6069940cdcb/diffusion_models/z-anime-base-bf16.safetensors \
    /comfyui/models/diffusion_models/z-anime-base-bf16.safetensors

ADD --checksum=sha256:72450b19758172c5a7273cf7de729d1c17e7f434a104a00167624cba94f68f15 \
    https://huggingface.co/Comfy-Org/z_image_turbo/resolve/6fc90a3b1b653e935a0d175e260736de25b84df5/split_files/text_encoders/qwen_3_4b_fp8_mixed.safetensors \
    /comfyui/models/text_encoders/qwen_3_4b_fp8_mixed.safetensors

ADD --checksum=sha256:afc8e28272cd15db3919bacdb6918ce9c1ed22e96cb12c4d5ed0fba823529e38 \
    https://huggingface.co/Comfy-Org/z_image_turbo/resolve/6fc90a3b1b653e935a0d175e260736de25b84df5/split_files/vae/ae.safetensors \
    /comfyui/models/vae/ae.safetensors
