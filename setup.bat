@echo off
chcp 65001 >nul
REM ComfyUI Windows Quick Setup Script

echo ========================================
echo ComfyUI Docker Setup Starting...
echo ========================================
echo.

REM 1. Create directories
echo [1/5] Creating directory structure...
mkdir models\checkpoints 2>nul
mkdir models\vae 2>nul
mkdir models\loras 2>nul
mkdir models\controlnet 2>nul
mkdir models\clip 2>nul
mkdir models\unet 2>nul
mkdir models\upscale_models 2>nul
mkdir input 2>nul
mkdir output 2>nul
mkdir custom_nodes 2>nul
echo Done: Directory structure created
echo.

REM 2. Build Docker image
echo [2/5] Building Docker image (10-20 min)...
docker-compose build
if %errorlevel% neq 0 (
    echo ERROR: Docker build failed
    pause
    exit /b 1
)
echo Done: Docker image built
echo.

REM 3. Model download option
echo [3/5] Model download
echo Do you want to download a base model?
echo 1. Stable Diffusion 1.5 (4GB, recommended)
echo 2. SDXL (7GB, high quality)
echo 3. Skip (download manually later)
set /p choice="Select (1-3): "

if "%choice%"=="1" (
    echo Please download SD 1.5 manually:
    echo https://huggingface.co/runwayml/stable-diffusion-v1-5/resolve/main/v1-5-pruned-emaonly.safetensors
    echo Save to: models\checkpoints\
) else if "%choice%"=="2" (
    echo Please download SDXL manually:
    echo https://huggingface.co/stabilityai/stable-diffusion-xl-base-1.0/resolve/main/sd_xl_base_1.0.safetensors
    echo Save to: models\checkpoints\
) else (
    echo Download models to models\checkpoints\ later
)
echo.

REM 4. Start ComfyUI
echo [4/5] Starting ComfyUI...
docker-compose up -d
if %errorlevel% neq 0 (
    echo ERROR: Docker start failed
    pause
    exit /b 1
)
echo.

echo [5/5] Waiting for ComfyUI to start (30 sec)...
timeout /t 30 /nobreak >nul
echo.

REM 5. Completion message
echo ========================================
echo ComfyUI Setup Complete!
echo ========================================
echo.
echo Open in browser:
echo http://localhost:8188
echo.
echo Useful commands:
echo   Check logs:    docker-compose logs -f
echo   Stop:          docker-compose down
echo   Restart:       docker-compose restart
echo   Check status:  docker-compose ps
echo.
echo See README.md for more details
echo ========================================
echo.
pause