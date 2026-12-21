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

# Pony Diffusion V6 XL and the Epic Fantasy style LoRA (Pony and SDXL variants), from Civitai 257749 and 470073.
ADD --checksum=sha256:67ab2fd8ec439a89b3fedb15cc65f54336af163c7eb5e4f2acc98f090a29b0b3 \
    https://civitai.com/api/download/models/290640?fileId=228616 \
    /comfyui/models/checkpoints/pony-diffusion-v6-xl.safetensors

ADD --checksum=sha256:361505e210ec03c406d2685588732dc9ffb902d510bf46f3cecaa54637ce0722 \
    https://civitai.com/api/download/models/522995?fileId=441187 \
    /comfyui/models/loras/epic-fantasy-pony.safetensors

ADD --checksum=sha256:8b9d0b5df5cedcec3fea64214ac5a25487b42e391c5d2cf89336ac7a60b3bf26 \
    https://civitai.com/api/download/models/560995?fileId=476944 \
    /comfyui/models/loras/epic-fantasy-xl.safetensors

# Krea 2 Turbo (reuses qwen_image_vae above) with two style LoRAs.
ADD --checksum=sha256:eb4dd8c612cfd10f64f25b057e6e6bbcb5737c94a7372177e456dbf7579502f1 \
    https://huggingface.co/Comfy-Org/Krea-2/resolve/588feaf955b08b9ac4723eeb751752ab045dba71/diffusion_models/krea2_turbo_fp8_scaled.safetensors \
    /comfyui/models/diffusion_models/krea2_turbo_fp8_scaled.safetensors

ADD --checksum=sha256:54bd5144df0bbc25dd6ccadfcb826b521445a1b06ae5a42570bdd2974ca87094 \
    https://huggingface.co/Comfy-Org/Krea-2/resolve/588feaf955b08b9ac4723eeb751752ab045dba71/text_encoders/qwen3vl_4b_fp8_scaled.safetensors \
    /comfyui/models/text_encoders/qwen3vl_4b_fp8_scaled.safetensors

ADD --checksum=sha256:ca42107783d9e517c5d62cb9a9db9ab2ba4887d90e9dad97a9d1a7fe6ff14c56 \
    https://huggingface.co/Comfy-Org/Krea-2/resolve/588feaf955b08b9ac4723eeb751752ab045dba71/loras/krea2_retroanime.safetensors \
    /comfyui/models/loras/krea2_retroanime.safetensors

ADD --checksum=sha256:831d0eb2f2acb9007714cb0de9ae0ea91e71b413d24bd08d5db77763c5d1e258 \
    https://civitai.com/api/download/models/3510320?fileId=3425531 \
    /comfyui/models/loras/krea2_liquidchrome.safetensors
