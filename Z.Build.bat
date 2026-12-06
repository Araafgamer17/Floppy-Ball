@echo off
setlocal

set "GAME_NAME=Floppy Ball"
set "LOVE_DIR=C:\Program Files\LOVE"

if not exist "main.lua" (
    echo [ERROR] main.lua not found in %CD%
    pause
    exit /b 1
)

if not exist "conf.lua" (
    echo [ERROR] conf.lua not found in %CD%
    pause
    exit /b 1
)

if not exist "%LOVE_DIR%\love.exe" (
    echo [ERROR] love.exe not found at "%LOVE_DIR%\love.exe"
    echo Edit LOVE_DIR at the top of Build.bat to point to your LOVE installation folder.
    pause
    exit /b 1
)

echo Cleaning old build files...
if exist "%GAME_NAME%.love" del /q "%GAME_NAME%.love"
if exist "%GAME_NAME%.exe" del /q "%GAME_NAME%.exe"

echo Packaging "%GAME_NAME%.love"...
powershell -NoProfile -Command "Compress-Archive -Path 'main.lua','conf.lua' -DestinationPath 'FloppyBall_temp.zip' -Force"
if errorlevel 1 (
    echo [ERROR] Failed to zip main.lua and conf.lua.
    pause
    exit /b 1
)
move /y "FloppyBall_temp.zip" "%GAME_NAME%.love" >nul

echo Building "%GAME_NAME%.exe"...
copy /b "%LOVE_DIR%\love.exe" + "%GAME_NAME%.love" "%GAME_NAME%.exe" >nul
if errorlevel 1 (
    echo [ERROR] Failed to fuse love.exe and "%GAME_NAME%.love".
    pause
    exit /b 1
)

del /q "%GAME_NAME%.love" >nul

if not exist "Texture" (
    echo [WARNING] "Texture" folder was not found next to "%GAME_NAME%.exe".
    echo Make sure your Texture folder is placed beside "%GAME_NAME%.exe" before running it.
)

echo.
echo Done! Built "%GAME_NAME%.exe" successfully.
pause