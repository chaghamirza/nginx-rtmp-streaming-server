# Start-Audio.ps1
$ErrorActionPreference = "Stop"
$Host.UI.RawUI.WindowTitle = "Remote VJ Audio Sender - Secure"


$SERVER_IP = "162.55.59.125"
$PORT = "9999"
$LATENCY = "800"
$PASSPHRASE = "SecureAudioPass123!"

$FFMPEG_PATH = Join-Path $PSScriptRoot "apps\ffmpeg.exe" # فرض بر این است که ffmpeg را در پوشه bin گذاشته‌اید

Clear-Host
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "       Remote VJ Audio Sender (AES-256 Encrypted)   " -ForegroundColor Green
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "Scanning for available microphones..." -ForegroundColor Yellow


$ffmpegOutput = & $FFMPEG_PATH -list_devices true -f dshow -i dummy 2>&1
$micList = $ffmpegOutput | Select-String -Pattern "\]  `"(.*)`"" | ForEach-Object { $_.Matches.Groups[1].Value } | Where-Object { $_ -notmatch "dummy" -and $_ -notmatch "video" }


$micList = $micList | Select-Object -Unique

if ($micList.Count -eq 0) {
    Write-Host "No microphones found! Please check your hardware." -ForegroundColor Red
    Pause
    Exit
}


Write-Host "`nPlease select your microphone from the list below:`n"
for ($i = 0; $i -lt $micList.Count; $i++) {
    Write-Host ("[{0}] {1}" -f ($i+1), $micList[$i]) -ForegroundColor White
}

$selection = 0
while ($selection -lt 1 -or $selection -gt $micList.Count) {
    $input = Read-Host "`nEnter the number of your microphone"
    [int]::TryParse($input, [ref]$selection) | Out-Null
}

$selectedMic = $micList[$selection - 1]
Write-Host "`nYou selected: $selectedMic" -ForegroundColor Green
Write-Host "Connecting to Secure Server... Press CTRL+C to stop.`n" -ForegroundColor Yellow


while ($true) {
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Broadcasting audio..." -ForegroundColor Cyan

    & $FFMPEG_PATH -f dshow -i audio="$selectedMic" -c:a aac -b:a 48k -ar 22050 -ac 1 -f mpegts "srt://${SERVER_IP}:${PORT}?pkt_size=1316&latency=${LATENCY}&passphrase=${PASSPHRASE}&pbkeylen=32"
    
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Connection lost. Reconnecting in 3 seconds..." -ForegroundColor Red
    Start-Sleep -Seconds 3
}
