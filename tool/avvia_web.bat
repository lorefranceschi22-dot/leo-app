@echo off
rem Avvia LEO nel browser in modalita' sviluppo: http://localhost:8080
cd /d "%~dp0.."
call "%USERPROFILE%\flutter\bin\flutter.bat" run -d web-server --web-port 8080 --web-hostname localhost
