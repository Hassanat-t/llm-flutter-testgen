@echo off
rem Daily batch, run by Windows Task Scheduler. Free tiers: Gemini about 20 requests/day,
rem Groq gpt-oss 200k tokens/day. Each model stops by itself when its daily quota is used
rem up; runs already done are skipped.
cd /d "%~dp0.."
set PYTHONIOENCODING=utf-8
set PATH=C:\flutter\flutter\bin;%PATH%
echo ===== %DATE% %TIME% >> results\gemini_daily.log
C:\Python313\python.exe scripts\run.py >> results\gemini_daily.log 2>&1
