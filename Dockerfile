FROM nvidia/cuda:12.8.0-devel-ubuntu22.04

# 환경변수 설정
ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    PYTHONPATH=/app/ComfyUI

# ----------------------------
# 1️⃣ 시스템 패키지 설치
# ----------------------------
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3.10 \
    python3.10-venv \
    python3.10-dev \
    git \
    wget \
    curl \
    build-essential \
    cmake \
    ninja-build \
    libopenblas-dev \
    libgl1-mesa-glx \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender-dev \
    libgomp1 \
    ffmpeg \
    && apt-get clean && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

WORKDIR /app

# ----------------------------
# 2️⃣ 가상환경 생성
# ----------------------------
RUN python3.10 -m venv /app/venv

# ----------------------------
# 3️⃣ pip 업그레이드
# ----------------------------
RUN /app/venv/bin/pip install --upgrade pip setuptools wheel

# ----------------------------
# 4️⃣ PyTorch nightly 설치 (CUDA 12.8)
# ----------------------------
RUN /app/venv/bin/pip install --pre torch torchvision torchaudio \
    --index-url https://download.pytorch.org/whl/nightly/cu128

# ----------------------------
# 5️⃣ ComfyUI 클론
# ----------------------------
RUN git clone https://github.com/comfyanonymous/ComfyUI.git /app/ComfyUI

# ----------------------------
# 6️⃣ requirements 설치
# ----------------------------
COPY requirements.txt /app/requirements.txt
RUN --mount=type=cache,target=/root/.cache/pip \
    /app/venv/bin/pip install -r /app/requirements.txt

# ComfyUI 자체 requirements도 설치
RUN --mount=type=cache,target=/root/.cache/pip \
    /app/venv/bin/pip install -r /app/ComfyUI/requirements.txt

# ----------------------------
# 7️⃣ 주요 디렉토리 생성
# ----------------------------
RUN mkdir -p /app/ComfyUI/models/checkpoints \
    /app/ComfyUI/models/vae \
    /app/ComfyUI/models/loras \
    /app/ComfyUI/models/controlnet \
    /app/ComfyUI/models/clip \
    /app/ComfyUI/models/unet \
    /app/ComfyUI/models/upscale_models \
    /app/ComfyUI/input \
    /app/ComfyUI/output \
    /app/ComfyUI/temp \
    /app/ComfyUI/custom_nodes

# ----------------------------
# 8️⃣ 설치 확인
# ----------------------------
RUN /app/venv/bin/pip list | grep -iE "torch|pillow|numpy|transformers|diffusers|xformers|bitsandbytes"

# ----------------------------
# 9️⃣ 포트 노출
# ----------------------------
EXPOSE 8188

# ----------------------------
# 🔟 볼륨 마운트 포인트 (선택)
# ----------------------------
VOLUME ["/app/ComfyUI/models", "/app/ComfyUI/input", "/app/ComfyUI/output", "/app/ComfyUI/custom_nodes"]

# ----------------------------
# 1️⃣1️⃣ 작업 디렉토리 설정
# ----------------------------
WORKDIR /app/ComfyUI

# ----------------------------
# 1️⃣2️⃣ 시작 명령
# ----------------------------
CMD ["/app/venv/bin/python", "main.py", "--listen", "0.0.0.0", "--port", "8188"]
