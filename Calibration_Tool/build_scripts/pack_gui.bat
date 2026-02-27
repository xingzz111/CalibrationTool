@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo ========================================
echo   Calibration Tool GUI Packaging Script
echo ========================================
echo.

REM Check if Python is installed
python --version >nul 2>&1
if errorlevel 1 (
    echo [Error] Python not found, please install Python 3.7+
    pause
    exit /b 1
)

REM Check if PyInstaller is installed
pyinstaller --version >nul 2>&1
if errorlevel 1 (
    echo [Info] Installing PyInstaller...
    pip install pyinstaller
    if errorlevel 1 (
        echo [Error] PyInstaller installation failed
        pause
        exit /b 1
    )
)

REM Check if PySide6 is installed
python -c "import PySide6" >nul 2>&1
if errorlevel 1 (
    echo [Info] Installing PySide6...
    pip install PySide6
    if errorlevel 1 (
        echo [Error] PySide6 installation failed
        pause
        exit /b 1
    )
)

REM Check if pyserial is installed
python -c "import serial" >nul 2>&1
if errorlevel 1 (
    echo [Info] Installing pyserial...
    pip install pyserial
    if errorlevel 1 (
        echo [Error] pyserial installation failed
        pause
        exit /b 1
    )
)

echo [Info] All dependency checks passed, starting packaging...
echo.

if exist "CalibrationTool.spec" (
    echo [Info] Found CalibrationTool.spec, using it...
    pyinstaller --clean --noconfirm CalibrationTool.spec
) else (
    echo [Error] CalibrationTool.spec not found!
    echo [Info] Attempting to build using command line arguments...
    
    REM Build using command line arguments if spec file is missing
    pyinstaller --noconfirm --onefile --windowed ^
        --name "CalibrationTool" ^
        --icon "../assets/images/icon.png" ^
        --paths "../src" ^
        --add-data "../config/calibration_config.json;config" ^
        --add-data "../config/manual_index_map.json;config" ^
        --add-data "../assets;assets" ^
        --hidden-import "PySide6.QtWidgets" ^
        --hidden-import "PySide6.QtCore" ^
        --hidden-import "PySide6.QtGui" ^
        --hidden-import "serial" ^
        --hidden-import "calibration_functions" ^
        "../src/calibration_gui.py"
)

if errorlevel 1 (
    echo.
    echo [Error] Packaging failed, please check error messages
    pause
    exit /b 1
)

echo.
echo [Success] Packaging completed!
echo.
echo Generated file location:
echo   - dist\CalibrationTool.exe
echo.
pause
