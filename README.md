# ComfyUI worker

RunPod Serverless worker: `worker-comfyui` s modely přímo v image, takže nepotřebuje Network Volume.

- `qwen_image_2512`: Qwen-Image 2512 (Apache 2.0) s 8krokovou Lightning LoRA
- `realvis-xl`: RealVisXL V5.0
- `triple-headed-monkeys-xl`: Triple Headed Monkey XL
- upscalery RealESRGAN x4plus a 4x-UltraSharp
- detektor obličejů face_yolov8m a uzly Impact Pack (FaceDetailer)
