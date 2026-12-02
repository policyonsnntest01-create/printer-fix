@echo off
setlocal
title Fix Network Printer Error (0x00000709 / 0x0000011b / RPC 1726)

:: Tu dong xin quyen Administrator neu chua co
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Dang yeu cau quyen Administrator...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

echo ============================================================
echo   SUA LOI KET NOI MAY IN MANG (Windows 10 / Windows 11)
echo ============================================================
echo.

echo [1/4] Dang dung dich vu Print Spooler...
net stop spooler >nul 2>&1

echo [2/4] Dang xoa cac lenh in bi ket trong hang doi...
del /Q /F "%SystemRoot%\System32\spool\PRINTERS\*.*" >nul 2>&1

echo [3/4] Dang cau hinh Registry sua loi RPC (0x00000709 / 0x0000011b)...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Print" /v RpcAuthnLevelPrivacyEnabled /t REG_DWORD /d 0 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Printers\RPC" /v RpcUseNamedPipeProtocol /t REG_DWORD /d 1 /f >nul

echo [4/4] Dang khoi dong lai dich vu Print Spooler...
net start spooler >nul 2>&1
if %errorlevel% neq 0 (
    echo [CANH BAO] Khong the khoi dong Print Spooler. Hay kiem tra lai Services.
) else (
    echo [OK] Da ap dung xong cau hinh sua loi va khoi dong lai Print Spooler!
)

echo.
echo ------------------------------------------------------------
echo Ban co muon ket noi luon may in mang khong?
echo  - Nhap duong dan may in (VD: \\ngandonghai\HP LaserJet Pro M404-M405 (Copy 1))
echo  - Hoac nhan Enter de bo qua va tu them may in thu cong.
echo ------------------------------------------------------------
set "PRINTER_PATH="
set /p "PRINTER_PATH=Duong dan may in: "

if not "%PRINTER_PATH%"=="" (
    echo.
    echo Dang ket noi toi "%PRINTER_PATH%" ...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "try { Add-Printer -ConnectionName $env:PRINTER_PATH -ErrorAction Stop; Write-Host '[OK] Ket noi may in thanh cong!' -ForegroundColor Green } catch { Write-Host ('[LOI] ' + $_.Exception.Message) -ForegroundColor Red }"
)

echo.
echo Hoan tat! Nhan phim bat ky de dong cua so...
pause >nul
