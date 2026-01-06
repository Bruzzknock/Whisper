@echo off
setlocal enabledelayedexpansion

set "VENV_DIR=venv"

where python >nul 2>nul
if errorlevel 1 (
  echo Python not found in PATH. Install Python 3.10+ and try again.
  exit /b 1
)

if not exist "%VENV_DIR%\Scripts\python.exe" (
  echo Creating virtual environment in "%VENV_DIR%"...
  python -m venv "%VENV_DIR%"
  if errorlevel 1 (
    echo Failed to create virtual environment.
    exit /b 1
  )
)

call "%VENV_DIR%\Scripts\activate.bat"
if errorlevel 1 (
  echo Failed to activate virtual environment.
  exit /b 1
)

python -m pip install --upgrade pip
if errorlevel 1 (
  echo Failed to upgrade pip.
  exit /b 1
)

where nvidia-smi >nul 2>nul
if errorlevel 1 (
  set "TORCH_INDEX_URL=--index-url https://download.pytorch.org/whl/cpu"
  echo No NVIDIA GPU detected; installing CPU-only PyTorch.
) else (
  set "TORCH_INDEX_URL=--index-url https://download.pytorch.org/whl/cu121"
  echo NVIDIA GPU detected; installing CUDA-enabled PyTorch.
)

python -m pip install torch torchvision torchaudio %TORCH_INDEX_URL%
if errorlevel 1 (
  echo Failed to install PyTorch.
  exit /b 1
)

python -m pip install --upgrade openai-whisper
if errorlevel 1 (
  echo Failed to install openai-whisper.
  exit /b 1
)

where ffmpeg >nul 2>nul
if errorlevel 1 (
  echo WARNING: ffmpeg not found in PATH. Install FFmpeg and add it to PATH.
)

echo Install complete.
exit /b 0
