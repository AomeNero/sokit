@echo off
setlocal enabledelayedexpansion

REM ============================================================
REM Sokit CMake Build & Package Script
REM Usage:
REM   build                  Release + static Qt (default)
REM   build debug            Debug + static Qt
REM   build dynamic          Release + dynamic Qt
REM   build debug dynamic    Debug + dynamic Qt
REM ============================================================

set SCRIPT_DIR=%~dp0
cd /d "%SCRIPT_DIR%"
pushd "%SCRIPT_DIR%..\.."
set PROJECT_DIR=%CD%
popd

REM --- parse args ---
set CONFIG=Release
set STATIC_CRT=ON
set QT_PATH=D:/Qt/5.14.2_static

:parse_args
if "%~1"=="" goto :done_parsing
if /i "%~1"=="debug" (
    set CONFIG=Debug
    shift
    goto :parse_args
)
if /i "%~1"=="dynamic" (
    set STATIC_CRT=OFF
    set QT_PATH=D:/Qt/5.14.2/5.14.2/msvc2017_64
    shift
    goto :parse_args
)
echo [WARN] Unknown arg: %~1
shift
goto :parse_args
:done_parsing

REM --- info ---
echo ============================================
echo   Sokit CMake Build
echo ============================================
echo   Config:    %CONFIG%
echo   StaticCRT: %STATIC_CRT%
echo   Qt Path:   %QT_PATH%
echo   Project:   %PROJECT_DIR%
echo ============================================
echo.

REM --- check cmake ---
where cmake >nul 2>&1
if errorlevel 1 (
    echo [ERROR] cmake not found in PATH
    goto :end
)

set GENERATOR=Visual Studio 17 2022
set PLATFORM=x64

echo [INFO] Generator: %GENERATOR%
echo [INFO] Platform:  %PLATFORM%
echo.

REM ============================================================
REM Step 1: Configure
REM ============================================================
echo [1/3] Configuring CMake...
set CMAKE_EXTRA=
if "%STATIC_CRT%"=="ON" set CMAKE_EXTRA=-DSTATIC_CRT=ON

cmake -B build -S . ^
    -G "%GENERATOR%" -A %PLATFORM% ^
    -DCMAKE_PREFIX_PATH="%QT_PATH%" ^
    %CMAKE_EXTRA%

if errorlevel 1 (
    echo.
    echo [ERROR] CMake configure failed. Check Qt path:
    echo   Static:      D:/Qt/5.14.2_static
    echo   Dynamic x64: D:/Qt/5.14.2/5.14.2/msvc2017_64
    echo   Dynamic x86: D:/Qt/5.14.2/5.14.2/msvc2017
    goto :end
)
echo.

REM ============================================================
REM Step 2: Build
REM ============================================================
echo [2/3] Building...
cmake --build build --config %CONFIG%

if errorlevel 1 (
    echo.
    echo [ERROR] Build failed
    goto :end
)

set BIN_DIR=%PROJECT_DIR%\bin
set EXE_SRC=build\%CONFIG%\sokit.exe
set QM_SRC=build\%CONFIG%\sokit.qm

if not exist "%EXE_SRC%" (
    echo.
    echo [ERROR] Output not found: %CD%\%EXE_SRC%
    goto :end
)

echo.
echo ============================================
echo   Build succeeded!
echo ============================================
echo   Output: %CD%\%EXE_SRC%
for %%F in ("%EXE_SRC%") do echo   Size:   %%~zF bytes
echo ============================================
echo.

REM ============================================================
REM Step 3: Package to bin/
REM ============================================================
echo [3/3] Packaging to bin\ ...

if not exist "%BIN_DIR%" mkdir "%BIN_DIR%"

echo   copy sokit.exe ...
copy /y "%EXE_SRC%" "%BIN_DIR%\sokit.exe" >nul
if errorlevel 1 echo   [WARN] copy sokit.exe failed

if exist "%QM_SRC%" (
    echo   copy sokit.qm ...
    copy /y "%QM_SRC%" "%BIN_DIR%\sokit.qm" >nul
)

REM ensure default config files exist (do not overwrite)
if not exist "%BIN_DIR%\sokit.ini" (
    echo   create sokit.ini ^(default^) ...
    type nul > "%BIN_DIR%\sokit.ini"
)
if not exist "%BIN_DIR%\sokit.txt" (
    echo   create sokit.txt ^(placeholder^) ...
    type nul > "%BIN_DIR%\sokit.txt"
)

REM --- windeployqt (copy Qt DLLs for dynamic builds only) ---
if "%STATIC_CRT%"=="OFF" (
    echo.
    echo   [INFO] Running windeployqt for Qt runtime DLLs...
    set WDQ="%QT_PATH%\bin\windeployqt.exe"

    if exist !WDQ! (
        echo   windeployqt: !WDQ!
        !WDQ! "%BIN_DIR%\sokit.exe" --no-translations --no-system-d3d-compiler --no-virtualkeyboard 2>nul
        if errorlevel 1 (
            echo   [WARN] windeployqt failed. Make sure Qt DLLs are in PATH.
        ) else (
            echo   Qt DLLs copied.
        )
    ) else (
        echo   [WARN] windeployqt.exe not found at !WDQ!
        echo          Dynamic build requires Qt DLLs to run.
        echo          Run manually: windeployqt bin\sokit.exe
        echo          Or use static build: build.bat
    )
)

REM --- create zip ---
echo.
echo   creating zip package...
set ZIP_NAME=sokit_%CONFIG%.zip
if "%STATIC_CRT%"=="ON" set ZIP_NAME=sokit_static.zip

powershell -NoProfile -Command ^
    "Compress-Archive -Path '%BIN_DIR%\sokit.exe','%BIN_DIR%\sokit.qm','%BIN_DIR%\sokit.ini','%BIN_DIR%\sokit.txt' -DestinationPath '%BIN_DIR%\%ZIP_NAME%' -Force"

if errorlevel 1 (
    echo   [WARN] zip failed
) else (
    echo   zip created: bin\%ZIP_NAME%
)

REM ============================================================
REM Summary
REM ============================================================
echo.
echo ============================================
echo   Package complete - bin\ contents:
echo ============================================
dir "%BIN_DIR%" /b /a-d 2>nul
echo ============================================

REM ============================================================
:end
echo.
echo Press any key to exit...
pause >nul
endlocal
