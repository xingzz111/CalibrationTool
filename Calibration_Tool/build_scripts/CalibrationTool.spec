# -*- mode: python ; coding: utf-8 -*-


a = Analysis(
    ['../src/calibration_gui.py'],
    pathex=['../src'],
    binaries=[],
    datas=[
        ('../config/calibration_config.json', 'config'),
        ('../config/manual_index_map.json', 'config'),
        ('../assets', 'assets')
    ],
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
    excludes=[],
    noarchive=False,
    optimize=0,
)
pyz = PYZ(a.pure)

exe = EXE(
    pyz,
    a.scripts,
    a.binaries,
    a.datas,
    [],
    name='CalibrationTool',
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=True,
    upx_exclude=[],
    runtime_tmpdir=None,
    console=False,
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch=None,
    codesign_identity=None,
    entitlements_file=None,
    icon=['../assets/images/icon.png'],
)
