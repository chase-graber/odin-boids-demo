@echo off
odin build src -out:out\main.exe

if "%~1" == "run" (
    out\main
)
