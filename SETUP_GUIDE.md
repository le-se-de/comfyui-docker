# ComfyUI 프로젝트 구성 가이드

## 📁 1단계: 프로젝트 디렉토리 생성

```bash
# 프로젝트 폴더 생성
mkdir comfyui-docker
cd comfyui-docker

# 필요한 하위 디렉토리 생성
mkdir -p models/checkpoints models/vae models/loras models/controlnet models/clip models/unet
mkdir -p input output custom_nodes
```

## 📄 2단계: 파일 배치

다운로드한 파일들을 다음과 같이 배치하세요:

```
comfyui-docker/
├── Dockerfile              # 다운로드한 파일
├── requirements.txt        # 다운로드한 파일
├── docker-compose.yml      # 다운로드한 파일
├── .dockerignore          # 다운로드한 파일
├── README.md              # 다운로드한 파일 (참고용)
├── models/                # 생성한 디렉토리
│   ├── checkpoints/       # SD 모델 저장
│   ├── vae/              # VAE 모델 저장
│   ├── loras/            # LoRA 모델 저장
│   ├── controlnet/       # ControlNet 모델 저장
│   ├── clip/             # CLIP 모델 저장
│   └── unet/             # UNET 모델 저장
├── input/                # 입력 이미지
├── output/               # 생성된 이미지
└── custom_nodes/         # 커스텀 노드
```

## 🚀 3단계: Docker 이미지 빌드 및 실행

### 방법 1: Docker Compose 사용 (추천)

```bash
# 1. 이미지 빌드 (최초 1회, 10-20분 소요)
docker-compose build

# 2. 컨테이너 실행
docker-compose up -d

# 3. 로그 확인
docker-compose logs -f

# 4. 브라우저에서 접속
# http://localhost:8188
```

### 방법 2: Docker 직접 사용

```bash
# 1. 이미지 빌드
docker build -t comfyui:latest .

# 2. 컨테이너 실행
docker run -d \
  --name comfyui \
  --gpus all \
  -p 8188:8188 \
  -v $(pwd)/models:/app/ComfyUI/models \
  -v $(pwd)/input:/app/ComfyUI/input \
  -v $(pwd)/output:/app/ComfyUI/output \
  -v $(pwd)/custom_nodes:/app/ComfyUI/custom_nodes \
  --shm-size 8g \
  comfyui:latest

# 3. 로그 확인
docker logs -f comfyui
```

## 📥 4단계: 모델 다운로드

ComfyUI를 사용하려면 최소 1개의 체크포인트 모델이 필요합니다.

### 옵션 A: Stable Diffusion 1.5 (가볍고 빠름)

```bash
cd models/checkpoints
wget https://huggingface.co/runwayml/stable-diffusion-v1-5/resolve/main/v1-5-pruned-emaonly.safetensors
```

### 옵션 B: SDXL (고품질)

```bash
cd models/checkpoints
wget https://huggingface.co/stabilityai/stable-diffusion-xl-base-1.0/resolve/main/sd_xl_base_1.0.safetensors
```

### 옵션 C: Flux (최신 모델, 가장 고품질)

```bash
# UNET
cd models/unet
wget https://huggingface.co/black-forest-labs/FLUX.1-schnell/resolve/main/flux1-schnell.safetensors

# CLIP
cd ../clip
wget https://huggingface.co/comfyanonymous/flux_text_encoders/resolve/main/clip_l.safetensors

# VAE
cd ../vae
wget https://huggingface.co/black-forest-labs/FLUX.1-schnell/resolve/main/ae.safetensors
```

## 🎯 5단계: ComfyUI 사용하기

1. **브라우저에서 접속**
   ```
   http://localhost:8188
   ```

2. **기본 워크플로우 테스트**
   - 좌측에서 "Load Default" 클릭
   - 우측 상단 "Queue Prompt" 클릭
   - 이미지 생성 대기

3. **생성된 이미지 확인**
   ```bash
   ls -lh output/
   ```

## 🔧 6단계: ComfyUI Manager 설치 (선택사항, 추천)

ComfyUI Manager를 설치하면 커스텀 노드를 쉽게 관리할 수 있습니다.

```bash
# 컨테이너 내부로 접속
docker exec -it comfyui /bin/bash

# Manager 설치
cd /app/ComfyUI/custom_nodes
git clone https://github.com/ltdrdata/ComfyUI-Manager.git

# 컨테이너 재시작
exit
docker-compose restart
```

재시작 후 웹 UI 우측 하단에 "Manager" 버튼이 생깁니다.

## 📊 7단계: 상태 확인

```bash
# 컨테이너 실행 상태
docker ps

# GPU 사용 확인
docker exec -it comfyui nvidia-smi

# 메모리 사용량
docker stats comfyui

# 설치된 패키지 확인
docker exec -it comfyui /app/venv/bin/pip list
```

## 🛑 중지 및 재시작

```bash
# 중지
docker-compose down

# 재시작
docker-compose up -d

# 완전 삭제 (이미지까지)
docker-compose down --rmi all
```

## 💾 백업 및 이전

### 중요한 데이터
- `models/` - 모델 파일 (용량 큼)
- `output/` - 생성된 이미지
- `custom_nodes/` - 커스텀 노드
- `input/` - 입력 이미지

### 백업 방법
```bash
# 전체 백업
tar -czf comfyui-backup.tar.gz models/ output/ custom_nodes/ input/

# 복원
tar -xzf comfyui-backup.tar.gz
```

## ⚡ 성능 최적화 팁

1. **메모리 부족 시**
   ```yaml
   # docker-compose.yml에서 수정
   shm_size: '16gb'  # 8gb → 16gb로 증가
   ```

2. **특정 GPU만 사용**
   ```yaml
   environment:
     - NVIDIA_VISIBLE_DEVICES=0  # GPU 0만 사용
   ```

3. **포트 변경**
   ```yaml
   ports:
     - "8888:8188"  # 8188 → 8888로 변경
   ```

## 🐛 문제 해결

### CUDA 오류
```bash
# NVIDIA 드라이버 확인
nvidia-smi

# Docker에서 GPU 인식 확인
docker run --rm --gpus all nvidia/cuda:12.8.0-base-ubuntu22.04 nvidia-smi
```

### 포트 충돌
```bash
# 8188 포트 사용 중인 프로세스 확인
lsof -i :8188

# 또는 docker-compose.yml에서 포트 변경
```

### 모델 로드 실패
```bash
# 모델 파일 권한 확인
ls -la models/checkpoints/

# 필요시 권한 수정
chmod -R 755 models/
```

## 📚 다음 단계

1. [ComfyUI 기본 워크플로우 튜토리얼](https://github.com/comfyanonymous/ComfyUI_examples)
2. [커스텀 노드 추천 리스트](https://github.com/ltdrdata/ComfyUI-Manager)
3. [Civitai에서 모델 찾기](https://civitai.com/)
