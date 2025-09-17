@echo off
setlocal enabledelayedexpansion

:loop

REM Read server IP from helper file (server_ip.txt). If missing, fall back to the literal IP.
set "SERVER_IP="
if exist server_ip.txt (
    for /f "usebackq delims=" %%I in ("server_ip.txt") do (
        set "line=%%~I"
        rem skip empty lines and lines starting with #
        if not "!line!"=="" (
            echo !line! | findstr /b "#" >nul || (
                set "SERVER_IP=!line!"
                goto :have_ip
            )
        )
    )
)
:have_ip
rem If SERVER_IP is not defined, log an error and skip this iteration
if not defined SERVER_IP (
    set "ERRMSG=No server IP found in server_ip.txt; please create server_ip.txt with the server IP on the first non-empty non-# line"
    rem add timestamp and append to error_log.txt
    set "TS=%DATE% %TIME%"
    echo !TS! - !ERRMSG!>>error_log.txt
    echo !ERRMSG!
    REM Exit script instead of looping
    exit /b 1
)

REM Fix: Use delayed expansion for both PLAYERS and PING
set "PLAYERS="
set "PING="
set "FOUND_LINE=0"
for /f "delims=" %%b in ('python -m mcstatus %SERVER_IP%') do (
    set "FOUND_LINE=1"
    echo %%b | findstr /b "players:" >nul && set "PLAYERS=!PLAYERS! %%b"
    echo %%b | findstr /b "ping:" >nul && set "PING=!PING! %%b"
)
if !FOUND_LINE! == 0 (
    set "PLAYERS="
    set "PING="
)

if "!PLAYERS!"=="" (
    set "MESSAGE_CONTENT=Offline"
) else (
    set "MESSAGE_CONTENT=Online"
)

REM Read previous players content from file
set "PREV_PLAYERS="
if exist last_players.txt (
    set /p PREV_PLAYERS=<last_players.txt
)

REM --- Execution counter: force-send every 8th execution ---
set "COUNTER_FILE=execution_counter.txt"
set /a SEND_EVERY=8
set "COUNTER=0"
if exist %COUNTER_FILE% (
    set /p COUNTER=<%COUNTER_FILE%
)
rem ensure COUNTER is numeric
for /f "delims=" %%C in ("%COUNTER%") do set "COUNTER=%%~C"
if "%COUNTER%"=="" set "COUNTER=0"
set /a COUNTER=(%COUNTER%+1)
echo %COUNTER% > %COUNTER_FILE%
set /a MODULO=(%COUNTER% %% %SEND_EVERY%)


REM Compare and send webhook if PLAYERS changed OR if counter reached the send interval
if not "!PLAYERS!"=="!PREV_PLAYERS!" (
    echo !PLAYERS!>last_players.txt
    call :send_payload write_last
) else if "%MODULO%"=="0" (
    call :send_payload no_write
) else (
    echo No change in players. Webhook not sent.
)

echo !MESSAGE_CONTENT!

REM Wait for 15 minutes (900 seconds)
ping -n 901 127.0.0.1 >nul

goto loop

:send_payload
rem %1 = write_last|no_write
del payload.json >nul 2>nul
if defined PLAYERS (
    set "DETAILS=!PLAYERS!\n!PING!"
)
if defined DETAILS (
    echo {>payload.json
    echo   "embeds": [>>payload.json
    echo     {>>payload.json
    echo       "title": "Server Status",>>payload.json
    echo       "description": "**!MESSAGE_CONTENT!**",>>payload.json
    echo       "color": 65280,>>payload.json
    echo       "fields": [>>payload.json
    echo         {>>payload.json
    echo           "name": "Details",>>payload.json
    echo           "value": "!DETAILS!" >>payload.json
    echo         }>>payload.json
    echo       ]>>payload.json
    echo     }>>payload.json
    echo   ]>>payload.json
    echo }>>payload.json
) else (
    echo {>payload.json
    echo   "embeds": [>>payload.json
    echo     {>>payload.json
    echo       "title": "Server Status",>>payload.json
    echo       "description": "**!MESSAGE_CONTENT!**",>>payload.json
    echo       "color": 16711680>>payload.json
    echo     }>>payload.json
    echo   ]>>payload.json
    echo }>>payload.json
)



rem Send to each webhook listed in webhook_urls.txt (ignore lines starting with #).
rem If the file doesn't exist or contains no valid URLs, log an error to error_log.txt
set "SENT_ANY=0"
if exist webhook_urls.txt (
    for /f "delims=" %%U in ('findstr /b /v "#" webhook_urls.txt') do call send_webhook.bat "%%U"
)
if "%SENT_ANY%"=="0" (
    rem No webhook URLs found; log an error and skip sending
    set "ERRMSG=No webhook URLs found in webhook_urls.txt; payload not sent"
    set "TS=%DATE% %TIME%"
    echo !TS! - !ERRMSG!>>error_log.txt
    echo !ERRMSG!
    del payload.json >nul 2>nul
    set "DETAILS="
    goto loop
)
del payload.json

if "%~1"=="write_last" (
    echo !PLAYERS!>last_players.txt
    echo Sent webhook: !MESSAGE_CONTENT!
) else (
    echo Forced send due to execution counter (every %SEND_EVERY%): !MESSAGE_CONTENT!
)

set "DETAILS="
goto loop

