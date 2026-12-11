# Publie le code sur GitHub ; Render redeploie automatiquement ensuite.
# Garde-fou : aucun fichier sensible (.env, instance/, base SQLite) ne doit partir sur GitHub.
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    git add -A
    if ($LASTEXITCODE -ne 0) { throw 'Git n a pas pu preparer les fichiers.' }

    $sensibles = @(git diff --cached --name-only | Where-Object {
        $_ -match '(^|/)\.env$' -or $_ -match '^instance/' -or $_ -match '\.(sqlite|sqlite3|db)$'
    })
    if ($sensibles.Count -gt 0) {
        git reset -q
        throw ('Publication annulee : fichiers sensibles detectes (' + ($sensibles -join ', ') + '). Verifiez .gitignore.')
    }

    git diff --cached --quiet
    if ($LASTEXITCODE -eq 1) {
        $datePublication = Get-Date -Format 'yyyy-MM-dd HH:mm'
        git commit -m "Mise a jour Roro Service $datePublication"
        if ($LASTEXITCODE -ne 0) { throw 'Le commit a echoue.' }
    }
    elseif ($LASTEXITCODE -eq 0) {
        Write-Host 'Aucune nouvelle modification : envoi des commits locaux en attente.' -ForegroundColor Yellow
    }
    else { throw 'Impossible de verifier les modifications Git.' }

    git push origin main
    if ($LASTEXITCODE -ne 0) { throw 'Le push a echoue. Verifiez votre connexion GitHub puis relancez .\publier.ps1.' }

    Write-Host 'Code envoye sur GitHub. Render lance le redeploiement automatiquement.' -ForegroundColor Green
}
finally {
    Pop-Location
}
