@echo off
setlocal disableDelayedExpansion

:: Set watermark string from argument (default: " (watermark)")
set "watermark= (watermark)"
if not "%~1"=="" set "watermark=%~1"

:: Get the full name of this batch script (to skip it)
set "scriptname=%~nx0"

echo Removing "%watermark%" from file names in the current folder...
echo.

for /f "delims=" %%A in ('dir /b /a-d') do (
    :: Skip the batch file itself
    if /i not "%%A"=="%scriptname%" (
        call :Process "%%A"
    ) else (
        echo Skipping self: "%%A"
    )
)

echo.
echo Done.
exit /b

:Process
set "old=%~1"
set "new=%old:%watermark%=%"
if not "%old%"=="%new%" (
    echo Renaming: "%old%"  --^>  "%new%"
    ren "%old%" "%new%"
) else (
    echo Skipping: "%old%" (no change)
)
exit /b