@echo off
rem Publie le code sur GitHub ; Render redeploie automatiquement ensuite.
rem Garde-fou : aucun fichier sensible (.env, instance\, base SQLite) ne doit partir sur GitHub.
setlocal
cd /d "%~dp0"

where git >nul 2>nul
if errorlevel 1 (
    echo Git n'est pas installe ou n'est pas dans le PATH.
    echo Installez Git for Windows, puis rouvrez l'invite de commandes.
    pause
    exit /b 1
)

git add -A
if errorlevel 1 exit /b 1

set "STAGED=%TEMP%\roro-staged-%RANDOM%.txt"
git diff --cached --name-only > "%STAGED%"
findstr /i /r "^\.env$ ^instance/ \.sqlite$ \.sqlite3$ \.db$" "%STAGED%" >nul
if not errorlevel 1 (
    git reset -q
    del "%STAGED%" >nul 2>nul
    echo Publication annulee : fichiers sensibles detectes. Verifiez .gitignore.
    pause
    exit /b 1
)
del "%STAGED%" >nul 2>nul

git diff --cached --quiet
if errorlevel 2 exit /b 1
if errorlevel 1 (
    git commit -m "Mise a jour Roro Service"
    if errorlevel 1 exit /b 1
) else (
    echo Aucune nouvelle modification : envoi des commits locaux en attente.
)

git push origin main
if errorlevel 1 (
    echo L'envoi a echoue. Verifiez l'authentification GitHub.
    pause
    exit /b 1
)

echo Code envoye sur GitHub. Render lance le redeploiement automatiquement.
pause
