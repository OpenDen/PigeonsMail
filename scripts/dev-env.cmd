@echo off
setlocal EnableExtensions EnableDelayedExpansion
rem Call this file before using cargo from Command Prompt:
rem   call scripts\dev-env.cmd

set "RUST_BIN="
for %%F in ("%USERPROFILE%\.cargo\bin\cargo.exe") do if exist "%%~fF" if %%~zF GTR 0 set "RUST_BIN=%USERPROFILE%\.cargo\bin"
if not defined RUST_BIN (
    for /d %%D in ("%ProgramFiles%\Rust stable MSVC *") do if exist "%%~fD\bin\cargo.exe" (
        for %%F in ("%%~fD\bin\cargo.exe") do if %%~zF GTR 0 set "RUST_BIN=%%~fD\bin"
    )
)
if defined RUST_BIN set "PATH=%RUST_BIN%;%PATH%"
set "PATH=C:\Strawberry\perl\bin;%PATH%"

where cargo >nul 2>nul
if errorlevel 1 (
    echo [ERROR] A working Cargo executable was not found in %%USERPROFILE%%\.cargo\bin or Program Files.
    echo Install Rust stable from https://rustup.rs/ and open a new terminal.
    exit /b 1
)

where cl >nul 2>nul
if errorlevel 1 (
    set "VSWHERE=!ProgramFiles(x86)!\Microsoft Visual Studio\Installer\vswhere.exe"
    if not exist "!VSWHERE!" (
        echo [ERROR] Visual Studio Build Tools with Desktop development with C++ is not installed.
        echo Install it from https://visualstudio.microsoft.com/visual-cpp-build-tools/
        exit /b 1
    )

    for /f "usebackq tokens=*" %%I in (`"!VSWHERE!" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "VSINSTALL=%%I"
    if not defined VSINSTALL (
        echo [ERROR] The MSVC C++ toolchain is missing from Visual Studio Build Tools.
        exit /b 1
    )
    if exist "!VSINSTALL!\Common7\Tools\VsDevCmd.bat" (
        call "!VSINSTALL!\Common7\Tools\VsDevCmd.bat" -arch=x64 -host_arch=x64 >nul
    )
)

endlocal & set "PATH=%PATH%" & set "INCLUDE=%INCLUDE%" & set "LIB=%LIB%" & set "LIBPATH=%LIBPATH%" & set "VCINSTALLDIR=%VCINSTALLDIR%" & set "VCToolsInstallDir=%VCToolsInstallDir%" & set "WindowsSdkDir=%WindowsSdkDir%" & set "UniversalCRTSdkDir=%UniversalCRTSdkDir%" & set "UCRTVersion=%UCRTVersion%"
exit /b 0
