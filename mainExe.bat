@echo off
setlocal

call "%~dp0scripts\dev-env.cmd"
if errorlevel 1 exit /b 1

pushd "%~dp0"
cargo clean
if errorlevel 1 goto :failed
cargo build --release -p pigeonmail-app
if errorlevel 1 goto :failed
.\target\release\pigeonmail-app.exe
set "RESULT=%ERRORLEVEL%"
popd
exit /b %RESULT%

:failed
set "RESULT=%ERRORLEVEL%"
popd
exit /b %RESULT%