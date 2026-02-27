#!/bin/bash

# ========================================
#   Calibration Tool GUI Packaging Script (macOS)
# ========================================

# Exit on error
set -e

# Get script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
DIST_DIR="$PROJECT_DIR/dist"
BUILD_DIR="$PROJECT_DIR/build"
EXE_NAME="CalibrationTool"

echo "========================================"
echo "  Packaging for macOS"
echo "========================================"
echo "Project Directory: $PROJECT_DIR"
echo "Output Directory:  $DIST_DIR"
echo ""

# Check Python 3
if ! command -v python3 &> /dev/null; then
    echo "[Error] Python 3 not found. Please install Python 3."
    read -n 1 -s -r -p "Press any key to exit..."
    exit 1
fi
echo "[Info] Using Python: $(python3 --version)"

# Check and install dependencies
echo "[Info] Checking dependencies..."
MISSING_PACKAGES=""
if ! python3 -c "import PySide6" 2>/dev/null; then MISSING_PACKAGES="$MISSING_PACKAGES PySide6"; fi
if ! python3 -c "import serial" 2>/dev/null; then MISSING_PACKAGES="$MISSING_PACKAGES pyserial"; fi
if ! python3 -c "import PyInstaller" 2>/dev/null; then MISSING_PACKAGES="$MISSING_PACKAGES pyinstaller"; fi

if [ ! -z "$MISSING_PACKAGES" ]; then
    echo "[Info] Installing missing packages: $MISSING_PACKAGES"
    pip3 install $MISSING_PACKAGES
fi

# Create Spec File
SPEC_FILE="$PROJECT_DIR/calibration_gui_mac.spec"
echo "[Info] Creating spec file: $SPEC_FILE"

cat > "$SPEC_FILE" << EOL
# -*- mode: python ; coding: utf-8 -*-

import sys
import os
from PyInstaller.utils.hooks import collect_all

block_cipher = None

# Project directory
project_dir = r'$PROJECT_DIR'

# Add data files
added_files = [
    (os.path.join(project_dir, 'config', 'calibration_config.json'), 'config'),
    (os.path.join(project_dir, 'config', 'manual_index_map.json'), 'config'),
    (os.path.join(project_dir, 'config', 'parameter_config.json'), 'config'),
    (os.path.join(project_dir, 'assets'), 'assets'),
]

a = Analysis(
    [os.path.join(project_dir, 'src', 'calibration_gui.py')],
    pathex=[os.path.join(project_dir, 'src')],
    binaries=[],
    datas=added_files,
    hiddenimports=[
        'PySide6.QtWidgets',
        'PySide6.QtCore',
        'PySide6.QtGui',
        'serial',
        'serial.tools.list_ports',
        'calibration_functions',
    ],
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=['tkinter'],
    win_no_prefer_redirects=False,
    win_private_assemblies=False,
    cipher=block_cipher,
    noarchive=False,
)

pyz = PYZ(a.pure, a.zipped_data, cipher=block_cipher)

exe = EXE(
    pyz,
    a.scripts,
    [],
    exclude_binaries=True,
    name='$EXE_NAME',
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=True,
    console=False,
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch=None,
    codesign_identity=None,
    entitlements_file=None,
    icon=os.path.join(project_dir, 'assets', 'images', 'icon.png'),
)

coll = COLLECT(
    exe,
    a.binaries,
    a.zipfiles,
    a.datas,
    strip=False,
    upx=True,
    upx_exclude=[],
    name='$EXE_NAME',
)

app = BUNDLE(
    coll,
    name='$EXE_NAME.app',
    icon=os.path.join(project_dir, 'assets', 'images', 'icon.png'),
    bundle_identifier=None,
)
EOL

# Run PyInstaller
echo "[Info] Running PyInstaller..."
# Ensure dist directory exists
mkdir -p "$DIST_DIR"

# Use local cache directory to avoid permission issues
export PYINSTALLER_CONFIG_DIR="$BUILD_DIR/pyinstaller_config"
mkdir -p "$PYINSTALLER_CONFIG_DIR"

# Run PyInstaller
pyinstaller --clean --noconfirm --distpath "$DIST_DIR" --workpath "$BUILD_DIR" "$SPEC_FILE"

# Check result
APP_PATH="$DIST_DIR/$EXE_NAME.app"
if [ -d "$APP_PATH" ]; then
    # Clean up the COLLECT folder (keep only the .app)
    COLLECT_FOLDER="$DIST_DIR/$EXE_NAME"
    if [ -d "$COLLECT_FOLDER" ]; then
        echo "[Info] Cleaning up intermediate files..."
        rm -rf "$COLLECT_FOLDER"
    fi

    echo ""
    echo "========================================"
    echo "  [Success] Packaging Completed!"
    echo "  App Bundle: $APP_PATH"
    echo "========================================"
else
    echo ""
    echo "========================================"
    echo "  [Error] Packaging Failed!"
    echo "========================================"
    read -n 1 -s -r -p "Press any key to exit..."
    exit 1
fi

# Cleanup spec file
rm "$SPEC_FILE"

echo ""
read -n 1 -s -r -p "Press any key to close..."
