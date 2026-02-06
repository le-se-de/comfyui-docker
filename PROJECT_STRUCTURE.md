# 프로젝트 구조

```
comfyui-docker/
│
├── 🔧 설정 파일
│   ├── Dockerfile                    # Docker 이미지 빌드 설정
│   ├── docker-compose.yml            # Docker Compose 설정
│   ├── requirements.txt              # Python 패키지 의존성
│   └── .dockerignore                 # Docker 빌드 제외 파일
│
├── 📖 문서
│   ├── README.md                     # 프로젝트 개요 및 기본 사용법
│   └── SETUP_GUIDE.md                # 상세 설치 및 구성 가이드
│
├── 🚀 설치 스크립트
│   ├── setup.sh                      # Linux/Mac 자동 설치 스크립트
│   └── setup.bat                     # Windows 자동 설치 스크립트
│
└── 📁 데이터 디렉토리 (생성 필요)
    ├── models/                       # AI 모델 저장소
    │   ├── checkpoints/              # 메인 모델 (SD 1.5, SDXL, 등)
    │   ├── vae/                      # VAE 모델
    │   ├── loras/                    # LoRA 모델
    │   ├── controlnet/               # ControlNet 모델
    │   ├── clip/                     # CLIP 텍스트 인코더
    │   ├── unet/                     # UNET 모델 (Flux 등)
    │   └── upscale_models/           # 업스케일 모델
    │
    ├── input/                        # 입력 이미지 저장
    ├── output/                       # 생성된 이미지 저장
    └── custom_nodes/                 # ComfyUI 커스텀 노드
```

## 🎯 각 파일/폴더의 역할

### 핵심 설정 파일

| 파일 | 용도 | 수정 필요 |
|------|------|----------|
| `Dockerfile` | ComfyUI 컨테이너 이미지 정의 | ❌ 불필요 |
| `docker-compose.yml` | 컨테이너 실행 설정 (포트, 볼륨 등) | 🟡 선택적 |
| `requirements.txt` | Python 패키지 목록 | 🟡 선택적 |
| `.dockerignore` | Docker 빌드 시 제외할 파일 | ❌ 불필요 |

### 문서

| 파일 | 내용 |
|------|------|
| `README.md` | 빠른 시작, 모델 다운로드, 기본 사용법 |
| `SETUP_GUIDE.md` | 단계별 상세 설치 가이드, 문제 해결 |

### 자동화 스크립트

| 파일 | 플랫폼 | 기능 |
|------|--------|------|
| `setup.sh` | Linux/Mac | 디렉토리 생성 → 빌드 → 모델 다운로드 → 실행 |
| `setup.bat` | Windows | 동일한 기능 (Windows용) |

### 데이터 디렉토리

| 폴더 | 설명 | 볼륨 마운트 |
|------|------|------------|
| `models/` | AI 모델 파일 저장 (GB 단위) | ✅ 영구 저장 |
| `input/` | ComfyUI에서 사용할 입력 이미지 | ✅ 영구 저장 |
| `output/` | ComfyUI가 생성한 결과 이미지 | ✅ 영구 저장 |
| `custom_nodes/` | 확장 기능 (노드) | ✅ 영구 저장 |

## 🔄 워크플로우

```
1. 프로젝트 생성
   └─> mkdir comfyui-docker && cd comfyui-docker

2. 파일 다운로드 및 배치
   └─> 5개 파일을 프로젝트 폴더에 복사

3. 자동 설치 (선택 A)
   └─> ./setup.sh 실행 (또는 setup.bat)

   또는 수동 설치 (선택 B)
   ├─> mkdir -p models/{checkpoints,vae,...}
   ├─> docker-compose build
   └─> docker-compose up -d

4. 모델 다운로드
   └─> models/checkpoints/에 .safetensors 파일 다운로드

5. 사용
   └─> http://localhost:8188 접속
```

## 💾 디스크 용량 요구사항

| 항목 | 용량 |
|------|------|
| Docker 이미지 | ~10GB |
| SD 1.5 모델 | ~4GB |
| SDXL 모델 | ~7GB |
| Flux 모델 | ~24GB |
| 커스텀 노드 | ~1-5GB |
| 출력 이미지 | 사용량에 따라 증가 |

**권장 여유 공간:** 최소 50GB
