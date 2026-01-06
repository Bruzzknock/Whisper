@echo off
setlocal EnableExtensions EnableDelayedExpansion

REM === Paths (relative to this script) ===
set "BASEDIR=%~dp0"
set "INROOT=%BASEDIR%Transcribe"
set "OUTROOT=%BASEDIR%Outputs"

REM === Activate venv ===
if exist "%BASEDIR%venv\Scripts\activate" (
  call "%BASEDIR%venv\Scripts\activate"
) else (
  echo [ERROR] venv not found at "%BASEDIR%venv". Create it or adjust this script.
  exit /b 1
)

REM === Args: name or filename (required), category (optional), language (optional) ===
REM Usage:
REM   transcribe.bat <video_or_file> [Category] [Language]
REM Notes:
REM   - Language default is AUTO (no --language flag passed).
REM   - Use ISO codes like de, en, hr, sr, etc.
REM   - To set language but skip Category, pass "-" as Category.

if "%~1"=="" (
  echo Usage: %~nx0 ^<video_name_or_file^> [Category] [Language]
  echo Examples:
  echo   %~nx0 video-vorlesung Vorlesung de
  echo   %~nx0 video-vorlesung - en
  echo   %~nx0 mylecture.mp3
  exit /b 1
)

set "ARG=%~1"
set "CATEGORY=%~2"
set "LANG=%~3"
set "BASENAME=%~n1"  REM name without extension

REM === Resolve input file inside .\Transcribe ===
set "INPUT="
if exist "%INROOT%\%ARG%" set "INPUT=%INROOT%\%ARG%"

if not defined INPUT (
  for %%E in (.mp3 .m4a .wav .mp4 .mkv .webm .aac .flac .ogg .weba) do (
    if exist "%INROOT%\%BASENAME%%%E" (
      set "INPUT=%INROOT%\%BASENAME%%%E"
      goto :found
    )
  )
)
:found

if not defined INPUT (
  echo [ERROR] File not found in "%INROOT%": %ARG%
  echo Put your media into the Transcribe folder or check the name.
  exit /b 1
)

REM === Build output directory ===
if "%CATEGORY%"=="" (
  set "OUTDIR=%OUTROOT%\%BASENAME%"
) else (
  if "%CATEGORY%"=="-" (
    set "OUTDIR=%OUTROOT%\%BASENAME%"
  ) else (
    set "OUTDIR=%OUTROOT%\%CATEGORY%\%BASENAME%"
  )
)
mkdir "%OUTDIR%" 2>nul

REM === Model & quality-first flags ===
set "MODEL=large-v3-turbo"
set "QUALITY_FLAGS=--beam_size 5 --temperature 0 --output_format all --verbose False"

REM === Language handling: default AUTO (no --language). If provided and not 'auto', pass it. ===
set "LANG_ECHO=auto"
set "LANG_FLAG="
if not "%LANG%"=="" (
  if /I not "%LANG%"=="auto" (
    set "LANG_FLAG=--language %LANG%"
    set "LANG_ECHO=%LANG%"
  )
)

echo === Transcribing ===
echo Input : "%INPUT%"
echo Output: "%OUTDIR%"
echo Model : %MODEL%"
echo Lang  : %LANG_ECHO%

REM === Try GPU (CUDA) first; fall back to CPU ===
python -m whisper "%INPUT%" --model %MODEL% --device cuda --fp16 True --output_dir "%OUTDIR%" %QUALITY_FLAGS% %LANG_FLAG%
if errorlevel 1 (
  echo [WARN] CUDA run failed, falling back to CPU...
  python -m whisper "%INPUT%" --model %MODEL% --device cpu --fp16 False --output_dir "%OUTDIR%" %QUALITY_FLAGS% %LANG_FLAG%
  if errorlevel 1 (
    echo [ERROR] CPU run also failed.
    exit /b 1
  )
)

echo Done. Files saved in: "%OUTDIR%"
endlocal
