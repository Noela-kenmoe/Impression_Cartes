# Script de non-regression de l’equipe – Sujet AN2-29 (NkRef)
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# Se placer a la racine du depot quel que soit le dossier d’appel
$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
Push-Location $RepoRoot

try {
    Write-Host "==================================================" -ForegroundColor Cyan
    Write-Host "   NON-REGRESSION - AN2-29 (Impression de cartes) " -ForegroundColor Cyan
    Write-Host "==================================================" -ForegroundColor Cyan

    # 1. Compilation via Jenga
    Write-Host "`n[1/2] Compilation du projet avec Jenga... " -ForegroundColor Yellow
    $jengaCmd = Get-Command jenga -ErrorAction SilentlyContinue
    if (-not $jengaCmd) {
        Write-Host "[ECHEC] L'outil 'jenga' est introuvable dans le PATH." -ForegroundColor Red
        exit 1
    }

    & jenga build
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ECHEC] Erreur de compilation Jenga (code $LASTEXITCODE)." -ForegroundColor Red
        exit $LASTEXITCODE
    }

    # 2. Verification et execution du binaire de test
    Write-Host "`n[2/2] Execution de la suite de test... " -ForegroundColor Yellow
    $exePath = Join-Path $RepoRoot "Build\Bin\Debug-Windows\NkRef\NkRef.exe"

    if (-not (Test-Path $exePath)) {
        Write-Host "[ECHEC] Executable introuvable : $exePath" -ForegroundColor Red
        exit 1
    }

    & $exePath
    $testExitCode = $LASTEXITCODE

    if ($testExitCode -ne 0) {
        Write-Host "`n[ECHEC] Regression detectee (code de sortie : $testExitCode)." -ForegroundColor Red
        exit $testExitCode
    }

    Write-Host "`n[SUCCES] Aucune regression detectee : tous les tests sont passes ! " -ForegroundColor Green
    exit 0
    
    # --- Test de retrocompatibilite NKRF v1 ---
    $compatExe = Join-Path $PSScriptRoot ".\Build\TestNkrefCompare.exe"
    if (-not (Test-Path $compatExe)) {
        Write-Host "[ECHEC] Binaire introuvable : $compatExe " -ForegroundColor Red
        exit 1
    }

    & $compatExe
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ECHEC] Test de retrocompatibilite NKRF echoue (code $LASTEXITCODE) " -ForegroundColor Red
        exit $LASTEXITCODE
    }

    Write-Host "[SUCCES] Non-regression et compatibilite NKRF v1 validees. " -ForegroundColor Green
    exit 0
 # --- Test d'annulation des gestes ---
$undoExe = Join-Path $PSScriptRoot "..\Build\TestNkRefUndo.exe"
if (-not (Test-Path $undoExe)) {
    Write-Host "[ECHEC] Binaire introuvable : $undoExe" -ForegroundColor Red
    exit 1
}

& $undoExe
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ECHEC] Test d'annulation des gestes echoue (code $LASTEXITCODE)" -ForegroundColor Red
    exit $LASTEXITCODE
}
     # --- TestNkRefSave (sauvegarde / reouverture NKRF + gabarit CardTemplate) ---
     $repoRoot = Split-Path -Parent $PSScriptRoot
       $saveTestDir = Join-Path $repoRoot "tests\TestNkRefSave"

    if ($LASTEXITCODE -ne 0) {
        throw "Echec de compilation de TestNkRefSave (code $LASTEXITCODE)"
    }

    $saveExe = Get-ChildItem -Path (Join-Path $saveTestDir "Build") -Recurse -Filter "TestSauvegde.exe" -ErrorAction SilentlyContinue |
        Select-Object -First 1 -ExpandProperty FullName

    if (-not $saveExe) {
        throw "TestSauvegde.exe introuvable sous tests\TestNkRefSave\Build"
    }

    $output = & $saveExe 2>&1
    $exitCode = $LASTEXITCODE
    $output | ForEach-Object { Write-Host $_ }

    if ($exitCode -ne 0) {
        throw "TestNkRefSave a echoue (code $exitCode)"
    }

    }


finally {
    Pop-Location
}





