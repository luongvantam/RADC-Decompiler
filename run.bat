@echo off
setlocal EnableDelayedExpansion

if not exist "hex_ropchain" mkdir "hex_ropchain"
if not exist "asm_ropchain" mkdir "asm_ropchain"

if not exist "radc.exe" (
    echo Executable 'radc.exe' not found. Trying to build...
    call build.bat
    if !errorlevel! neq 0 (
        echo [Error] Failed to build radc.exe! Please compile it manually.
        pause
        exit /b 1
    )
)

set "default_model=580vnx"
set "model_file=.radc_model"
set "model_name=!default_model!"

if exist "!model_file!" (
    set /p saved_model=<"!model_file!"
    if exist "!saved_model!\config.json" set "model_name=!saved_model!"
)

:loop
cls
echo ========================================
echo       radc - ROP Asm Decompiler
echo ========================================
echo Tip: Enter 'm' to change model, or 'q'/'exit' to quit.
echo Current model: !model_name!
echo.

set "filename="
set /p filename="Enter filename to decompile (e.g. test.txt): "

if "!filename!"=="" goto exit_loop
if /I "!filename!"=="q" goto exit_loop
if /I "!filename!"=="exit" goto exit_loop

if /I "!filename!"=="m" goto change_model
if /I "!filename!"=="model" goto change_model

:: Output filename = input name (no extension) + .asm
for %%I in ("!filename!") do set "out_filename=%%~nI.asm"

set "input_path="
if exist "hex_ropchain\!filename!" (
    set "input_path=hex_ropchain\!filename!"
) else if exist "!filename!" (
    set "input_path=!filename!"
) else (
    echo [Error] File not found: '!filename!'
    echo Please place your hex payload file into the hex_ropchain\ directory or the current directory.
    echo Press any key to try again...
    pause >nul
    goto loop
)

set "output_path=asm_ropchain\!out_filename!"

echo.
echo [*] Processing and decompiling '!input_path!'...

radc.exe "!model_name!" "!input_path!" "!output_path!"

if !errorlevel! equ 0 (
    echo.
    echo [OK] Decompilation completed successfully!
    echo - Output saved to: !output_path!
) else (
    echo.
    echo [Error] An error occurred while executing radc.exe.
)

echo.
echo Press any key to continue...
pause >nul
goto loop

:change_model
echo.
echo Available models:
for /d %%D in (*) do (
    if exist "%%D\config.json" (
        if /I "%%D"=="!model_name!" (
            echo   %%D [current]
        ) else (
            echo   %%D
        )
    )
)
echo.
set "selected_model="
set /p selected_model="Enter model name: "

if exist "!selected_model!\config.json" (
    set "model_name=!selected_model!"
    >"!model_file!" echo !model_name!
    echo.
    echo [+] Model changed to: !model_name!
) else (
    echo.
    echo [Error] Model not found: '!selected_model!'
)
echo.
echo Press any key to continue...
pause >nul
goto loop

:exit_loop
echo.
echo [*] Exiting program. Goodbye!
