"""Build-time check: start ComfyUI on the CPU and run the face detector once."""
import json
import subprocess
import sys
import time
import urllib.request

import torch

URL = "http://127.0.0.1:8188"
assert torch.version.cuda == "12.8", f"torch was replaced: {torch.__version__}"


def get(path, body=None):
    data = json.dumps(body).encode() if body else None
    req = urllib.request.Request(URL + path, data=data, headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=60) as res:
        return json.load(res)


server = subprocess.Popen([sys.executable, "main.py", "--cpu", "--port", "8188"], cwd="/comfyui")
try:
    for _ in range(180):
        try:
            nodes = get("/object_info")
            break
        except OSError:
            assert server.poll() is None, "ComfyUI exited"
            time.sleep(1)
    else:
        sys.exit("ComfyUI did not start")
    missing = {"FaceDetailer", "UltralyticsDetectorProvider", "BboxDetectorCombined_v2"} - nodes.keys()
    assert not missing, f"missing nodes: {missing}"

    def node(kind, **inputs):
        return {"class_type": kind, "inputs": inputs}

    prompt = {
        "1": node("EmptyImage", width=640, height=640, batch_size=1, color=0),
        "2": node("UltralyticsDetectorProvider", model_name="bbox/face_yolov8m.pt"),
        "3": node("BboxDetectorCombined_v2", bbox_detector=["2", 0], image=["1", 0], threshold=0.5, dilation=4),
        "4": node("MaskToImage", mask=["3", 0]),
        "5": node("PreviewImage", images=["4", 0]),
    }
    prompt_id = get("/prompt", {"prompt": prompt})["prompt_id"]
    for _ in range(180):
        history = get(f"/history/{prompt_id}")
        if prompt_id in history:
            status = history[prompt_id]["status"]
            assert status["status_str"] == "success", json.dumps(status)
            print("Face detector OK")
            break
        time.sleep(1)
    else:
        sys.exit("detector run timed out")
finally:
    server.terminate()
    server.wait(30)
