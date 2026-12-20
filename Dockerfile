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

# Qwen-Image 2512 with the 8-step Lightning LoRA: follows composition and scene prompts far better than SDXL.
ADD --checksum=sha256:5dc80554d5d83390046a2f4a94ece06afb7700bf7b0aaf8bde9769793875876b \
    https://huggingface.co/Comfy-Org/Qwen-Image_ComfyUI/resolve/1f12b17be14c89b026c51a91d67c32f84bb047bc/split_files/diffusion_models/qwen_image_2512_fp8_e4m3fn.safetensors \
    /comfyui/models/diffusion_models/qwen_image_2512_fp8_e4m3fn.safetensors

ADD --checksum=sha256:cb5636d852a0ea6a9075ab1bef496c0db7aef13c02350571e388aea959c5c0b4 \
    https://huggingface.co/Comfy-Org/Qwen-Image_ComfyUI/resolve/1f12b17be14c89b026c51a91d67c32f84bb047bc/split_files/text_encoders/qwen_2.5_vl_7b_fp8_scaled.safetensors \
    /comfyui/models/text_encoders/qwen_2.5_vl_7b_fp8_scaled.safetensors

ADD --checksum=sha256:b48fb1a8edd939354579c1cf0b403c92f28879b32dddbaaa91b9d424bfc72081 \
    https://huggingface.co/lightx2v/Qwen-Image-2512-Lightning/resolve/4609161e308ce82018a42c2a0c9b107e865bb751/Qwen-Image-2512-Lightning-8steps-V1.0-bf16.safetensors \
    /comfyui/models/loras/qwen-image-2512-lightning-8steps.safetensors

# Community anime checkpoints (Illustrious family): dense, polished illustration; tags plus short sentences.
ADD --checksum=sha256:f116b0c78ff441467b0cdc8f1936e1ed18ea31e9997c7b132b1b8db533f0bd04 \
    https://huggingface.co/LyliaEngine/waiIllustriousSDXL_v170/resolve/5ef4e2da7173a160ad04aebcaa2fdcd6d20ed792/waiIllustriousSDXL_v170.safetensors \
    /comfyui/models/checkpoints/wai-illustrious-v17.safetensors

ADD --checksum=sha256:6681e8e4b134c81f16533acedb0d406d7e5e366e1624b4105178c64d00b05d51 \
    https://huggingface.co/Laxhar/noobai-XL-1.1/resolve/814a274af2b8097c0828819d561ec74c7d0c6cea/NoobAI-XL-v1.1.safetensors \
    /comfyui/models/checkpoints/noobai-xl-v1.1.safetensors
