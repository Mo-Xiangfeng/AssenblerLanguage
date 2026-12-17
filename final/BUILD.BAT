@echo off
masm orbit.asm;
if errorlevel 1 goto done
link orbit.obj;
:done
