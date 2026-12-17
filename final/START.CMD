@echo off
pushd "%~dp0"
"%ProgramFiles(x86)%\DOSBox-0.74\DOSBox.exe" "%~dp0RUN.BAT" -exit
popd
