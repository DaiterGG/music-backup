@echo off
setlocal enabledelayedexpansion

echo Scanning audio files in: %cd%
echo -----------------------------------------

for %%F in (*.mp3 *.flac *.wav *.ogg *.m4a *.aac *.wma) do (
    if exist "%%F" (
        for /f "usebackq delims=" %%D in (`
            ffprobe -v error -show_entries format^=duration -of default^=noprint_wrappers^=1:nokey^=1 "%%F"
        `) do (
            set "duration=%%D"
        )

        call :format_time !duration!
        echo %%F - !formatted!
    )
)

echo -----------------------------------------
pause
exit /b

:format_time
setlocal
set "sec=%~1"

for /f "tokens=1,2 delims=." %%a in ("%sec%") do set /a total=%%a

set /a h=total/3600
set /a m=(total%%3600)/60
set /a s=total%%60

if %h% gtr 0 (
    set "out=%h%:%m:~0,2%:%s:~0,2%"
) else (
    set "out=%m%:%s:~0,2%"
)

endlocal & set "formatted=%out%"
exit /b
set /p DUMMY=Hit ENTER to exit...