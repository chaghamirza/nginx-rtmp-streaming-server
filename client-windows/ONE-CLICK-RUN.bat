@echo off
title Remote VJ Engine - Live Production
color 0A

set SERVER_IP=162.55.59.125
set VIDEO_PORT=8890
set VIDEO_PASS=SecureVideoPass123!


set "VLC_EXE="
if exist "%ProgramFiles%\VideoLAN\VLC\vlc.exe" (
    set "VLC_EXE=%ProgramFiles%\VideoLAN\VLC\vlc.exe"
) else if exist "%ProgramFiles(x86)%\VideoLAN\VLC\vlc.exe" (
    set "VLC_EXE=%ProgramFiles(x86)%\VideoLAN\VLC\vlc.exe"
)


if "%VLC_EXE%"=="" (
    echo [ERROR] VLC Media Player on your system was not found!
    echo Please install VLC Media Player from https://www.videolan.org/ and try again.
    pause
    exit /b 1
)


echo [INFO] Launching Audio Engine...
start "Remote VJ - Audio Sender" PowerShell.exe -NoProfile -ExecutionPolicy Bypass -Command "& '%~dp0Start-Audio.ps1'"

echo ====================================================
echo      Remote VJ Video Player (Live Monitor)
echo ====================================================
echo Do NOT close this window during the event.
echo.


:vlc_loop
echo [%time%] Launching Video Stream...

"%VLC_EXE%" "srt://%SERVER_IP%:%VIDEO_PORT%?streamid=read:live&passphrase=%VIDEO_PASS%" ^
  --network-caching=500 ^
  --clock-jitter=0 ^
  --no-drop-late-frames ^
  --no-skip-frames ^
  --fullscreen ^
  --no-video-title-show ^
  --vout=direct3d11

echo [%time%] Stream disconnected or closed. Reconnecting in 1 second...
timeout /t 1 >nul
goto vlc_loop
