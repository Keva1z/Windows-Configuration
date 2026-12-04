
@echo off

:: Check for administrator privileges
fltmc >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting administrator privileges...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

chcp 65001 > nul
cd /d "%~dp0"

:INPUT_IFACE
echo.
echo ============================================================
echo              PHYSICAL NETWORK INTERFACES
echo ============================================================
echo.

:: Display physical network interfaces
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$adapters = @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Sort-Object ifIndex);" ^
    "if ($adapters.Count -eq 0) {" ^
    "    Write-Host '  No physical network interfaces found.' -ForegroundColor Red;" ^
    "} else {" ^
    "    Write-Host ('  {0,-7} {1,-16} {2}' -f 'ID', 'STATUS', 'INTERFACE') -ForegroundColor White;" ^
    "    Write-Host ('  ' + ('-' * 85)) -ForegroundColor DarkGray;" ^
    "    foreach ($adapter in $adapters) {" ^
    "        $color = if ($adapter.Status -eq 'Up') { 'Green' } else { 'DarkGray' };" ^
    "        Write-Host ('  {0,-7}' -f $adapter.ifIndex) -NoNewline -ForegroundColor Cyan;" ^
    "        Write-Host ('{0,-16}' -f $adapter.Status.ToUpper()) -NoNewline -ForegroundColor $color;" ^
    "        Write-Host $adapter.InterfaceDescription -ForegroundColor White;" ^
    "    }" ^
    "    Write-Host ('  ' + ('-' * 85)) -ForegroundColor DarkGray;" ^
    "}"

echo.

set "IFACE="
set /p "IFACE=Enter physical interface ID: "

:: Validate numeric input
echo(%IFACE%| findstr /r /x "[1-9][0-9]*" >nul
if errorlevel 1 (
    echo [ERROR] Please enter a valid positive integer.
    goto INPUT_IFACE
)

:: Check if the physical network interface exists
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$id = [int]::Parse('%IFACE%');" ^
    "$adapter = Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.ifIndex -eq $id };" ^
    "if ($adapter) {" ^
    "    Write-Host (' [FOUND] ' + $adapter.Name + ' (' + $adapter.InterfaceDescription + ')') -ForegroundColor Green;" ^
    "    exit 0;" ^
    "} else {" ^
    "    Write-Host ' [ERROR] Physical network interface with this ID was not found.' -ForegroundColor Red;" ^
    "    exit 1;" ^
    "}"

if errorlevel 1 goto INPUT_IFACE

echo.

echo ===================================================
echo  Applying --wf-iface=%IFACE% to all strategies
echo ===================================================
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$iface = '%IFACE%';" ^
    "$utf8 = New-Object System.Text.UTF8Encoding($false);" ^
    "" ^
    "$files = Get-ChildItem -Path . -Filter '*.bat' | " ^
    "         Where-Object { $_.Name -ne '%~nx0' -and $_.Name -ne 'service.bat' };" ^
    "" ^
    "foreach ($file in $files) {" ^
    "    $content = [System.IO.File]::ReadAllText($file.FullName, $utf8);" ^
    "    $pattern = '--wf-iface=' + [regex]::Escape($iface) + '(?:\s|$|\r|\n)';" ^
    "" ^
    "    if ($content -match $pattern) {" ^
    "        Write-Host (' [ALREADY SET] ' + $file.Name) -ForegroundColor Yellow;" ^
    "    } elseif ($content -match '--wf-iface=\S+') {" ^
    "        $updated = $content -replace '--wf-iface=\S+', ('--wf-iface=' + $iface);" ^
    "        [System.IO.File]::WriteAllText($file.FullName, $updated, $utf8);" ^
    "        Write-Host (' [UPDATED]     ' + $file.Name) -ForegroundColor Cyan;" ^
    "    } else {" ^
    "        $appended = $content.TrimEnd() + ' --wf-iface=' + $iface + [Environment]::NewLine;" ^
    "        [System.IO.File]::WriteAllText($file.FullName, $appended, $utf8);" ^
    "        Write-Host (' [ADDED]       ' + $file.Name) -ForegroundColor Green;" ^
    "    }" ^
    "}"

echo.
echo Processing completed.
pause
