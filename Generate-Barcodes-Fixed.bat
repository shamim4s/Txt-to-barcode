@echo off
setlocal
title Code 128 Barcode Generator

REM Map the network share to a temporary drive because CMD cannot work directly
REM with UNC paths as its current directory.
pushd "%~dp0"
if errorlevel 1 (
    echo ERROR: Cannot access the folder:
    echo %~dp0
    pause
    exit /b 1
)

echo =====================================
echo       CODE 128 BARCODE GENERATOR
echo =====================================
echo.

powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\Create-Code128-PDF-Fixed.ps1"

if errorlevel 1 (
    echo.
    echo ERROR: Barcode PDF generation failed.
) else (
    echo.
    echo SUCCESS: barcodes.pdf has been created in:
    echo %CD%
)

echo.
popd
pause
endlocal
