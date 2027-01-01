@echo off
setlocal

:: Auto-elevate to Administrator so we can write to C:\Program Files\TailRemote\Web
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting Administrator permission...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

echo Updating TailRemote Web UI from https://github.com/how5day/tailremote ...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference = 'Stop';" ^
  "$target = 'C:\Program Files\TailRemote\Web';" ^
  "$backup = 'C:\Program Files\TailRemote\Web.bak';" ^
  "if (-not (Test-Path $target)) { throw \"Could not find $target\" };" ^
  "if (-not (Test-Path $backup)) { Write-Host 'Backing up original Web folder to Web.bak...'; Copy-Item $target $backup -Recurse };" ^
  "$zip = Join-Path $env:TEMP 'tailremote-main.zip';" ^
  "$tmp = Join-Path $env:TEMP 'tailremote-extract';" ^
  "Write-Host 'Downloading latest web UI from how5day/tailremote...';" ^
  "Invoke-WebRequest 'https://github.com/how5day/tailremote/archive/refs/heads/main.zip' -OutFile $zip;" ^
  "if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force };" ^
  "Expand-Archive $zip -DestinationPath $tmp -Force;" ^
  "Get-ChildItem $target -Force | Remove-Item -Recurse -Force;" ^
  "Copy-Item (Join-Path $tmp 'tailremote-main\web\*') $target -Recurse -Force;" ^
  "Write-Host '';" ^
  "Write-Host 'Done! Refresh the browser on your Honor MagicPad to see the new UI.' -ForegroundColor Green"

echo.
pause
