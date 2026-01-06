# Whisper Transcription Helper

This project provides a simple Windows batch script (`whisper.bat`) to run [OpenAI Whisper](https://github.com/openai/whisper) locally inside a virtual environment.  
It is optimized for **GPU acceleration** (CUDA, e.g. RTX 4070) and defaults to the **large-v3-turbo** model for high-quality transcription of long audio/video files.

## Usage

whisper.bat <videoname or filename> [Category] [Language]
<videoname or filename>:
Name of the file to whisper (with or without extension).
The file must be in the whisper/ folder.

[Category] (optional):
Subfolder name under Outputs/ where results will be stored.
If not given, results are saved to Outputs/<videoname>/.
If you want to skip category but still set a language, pass -.

[Language] (optional):
ISO code for language (e.g. de, en, sr).
Default is auto-detect.
Use auto explicitly if you want to be clear.

Output
Transcripts and subtitles are saved in the Outputs/ folder.

By default the script saves multiple formats:
.txt, .srt, .vtt, .tsv, .json.

## Examples
### With category

C:\Programming\AI\Whisper> whisper.bat video-vorlesung Vorlesung
=> Outputs\Vorlesung\video-vorlesung\*

### No category

C:\Programming\AI\Whisper> whisper.bat video-vorlesung
=> Outputs\video-vorlesung\*


### With extension (works too)

C:\Programming\AI\Whisper> whisper.bat video-vorlesung.mp3 Vorlesung
=> Outputs\Vorlesung\video-vorlesung\*


### Force language (German), no category


C:\Programming\AI\Whisper> whisper.bat video-vorlesung - de
=> Outputs\video-vorlesung\*


### Force language (English) with category


C:\Programming\AI\Whisper> whisper.bat mylecture Vorlesung en
=> Outputs\Vorlesung\mylecture\*

Requirements
Python 3.10+

Virtual environment (venv) with:

openai-whisper

torch (CUDA-enabled for GPU acceleration)

FFmpeg available in PATH

Notes
Default model: large-v3-turbo (high quality, GPU-friendly).

GPU is tried first (--device cuda). If it fails, script falls back to CPU.

For long lectures (1–3h), large-v3-turbo balances quality and VRAM usage (≈6 GB).

You can switch to large-v3 in the script for max accuracy if you prefer.