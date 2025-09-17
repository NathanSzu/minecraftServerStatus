@echo off
setlocal enabledelayedexpansion
set "WEBHOOK_URL=%~1"
if not "%WEBHOOK_URL%"=="" (
    echo Sending to webhook: %WEBHOOK_URL%
    curl -s -o curl_response.txt -w "%%{http_code}" -H "Content-Type: application/json" -X POST -d @payload.json "%WEBHOOK_URL%"
    echo Curl response:
    type curl_response.txt
    set SENT_ANY=1
)
endlocal
exit /b
