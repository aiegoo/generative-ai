@echo off
echo Converting audio files to correct format...
echo.

if not exist "ffmpeg.exe" (
    echo Error: ffmpeg.exe not found in this directory
    echo Please download ffmpeg and place ffmpeg.exe in the tools folder
    echo Download from: https://www.gyan.dev/ffmpeg/builds/
    pause
    exit /b 1
)

if not exist "..\wavs\" (
    echo Error: wavs folder not found
    echo Please create a wavs folder and place your recordings there
    pause
    exit /b 1
)

cd ..\wavs

for %%f in (*.wav) do (
    echo Converting %%f...
    ..\tools\ffmpeg.exe -i "%%f" -ar 22050 -ac 1 -c:a pcm_s16le "converted_%%f" -y
)

echo.
echo Conversion complete!
echo Original files kept, converted files have "converted_" prefix
echo You can delete the original files and rename the converted ones
pause
