# Compila LEO per il web e la pubblica su GitHub Pages (ramo gh-pages).
# Uso, dalla cartella del progetto:  powershell -ExecutionPolicy Bypass -File tool\pubblica_web.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$env:Path += ";$env:USERPROFILE\flutter\bin"
Set-Location $root

flutter test
if ($LASTEXITCODE -ne 0) { throw 'Test falliti: pubblicazione annullata.' }
# --no-tree-shake-icons: Smart App Control blocca font-subset.exe su questo PC.
# --no-web-resources-cdn: il motore grafico (CanvasKit) viene dal nostro sito
# e non da www.gstatic.com: niente richieste a Google e app usabile offline.
flutter build web --release --base-href /leo-app/ --no-tree-shake-icons --no-web-resources-cdn
if ($LASTEXITCODE -ne 0) { throw 'Compilazione fallita.' }

$remote = git remote get-url origin
$email = git config user.email
$tmp = Join-Path $env:TEMP ('leo-ghpages-' + [guid]::NewGuid())
New-Item -ItemType Directory $tmp | Out-Null
Copy-Item -Recurse "$root\build\web\*" $tmp
Remove-Item "$tmp\.last_build_id" -ErrorAction SilentlyContinue
New-Item -ItemType File "$tmp\.nojekyll" | Out-Null

Push-Location $tmp
git init -q -b gh-pages
git config user.name 'Lorenzo'
git config user.email $email
git add -A
git commit -q -m ('Pubblica LEO ' + (Get-Date -Format 'yyyy-MM-dd HH:mm'))
git push -q -f $remote gh-pages
Pop-Location
Remove-Item -Recurse -Force $tmp
Write-Host 'Pubblicato: https://lorefranceschi22-dot.github.io/leo-app/ (attivo in 1-2 minuti)'
