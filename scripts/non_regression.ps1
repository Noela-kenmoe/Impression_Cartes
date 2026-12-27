<<<<<<< HEAD
﻿# Script de non-regression de l’equipe – Sujet AN2-29 (NkRef)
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

   param(
    [string]$Jenga,
    [string]$Compiler
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$kit = Join-Path $root 'Kits/NKCanvasReseau'
$lib = Join-Path $kit 'lib/Debug-Windows'

if (-not $Jenga) {
    $jengaCommand = Get-Command 'jenga.cmd' -ErrorAction SilentlyContinue
    if ($jengaCommand) { $Jenga = $jengaCommand.Source }
}
if (-not $Jenga -and $env:NKCODE_TOOLS) {
    $candidate = Join-Path $env:NKCODE_TOOLS 'jenga.cmd'
    if (Test-Path -LiteralPath $candidate) { $Jenga = $candidate }
}
if (-not $Jenga) {
    $parent = Split-Path -Parent $root
    $candidates = @(Get-ChildItem -LiteralPath $parent -Directory -Filter 'NKCode*' -ErrorAction SilentlyContinue |
        ForEach-Object { Join-Path $_.FullName 'NKCode/tools/jenga.cmd' } |
        Where-Object { Test-Path -LiteralPath $_ })
    if ($candidates.Count -eq 1) { $Jenga = $candidates[0] }
}
if (-not $Jenga) {
    throw 'NKCode Jenga introuvable. Passez -Jenga avec le chemin complet vers NKCode\\tools\\jenga.cmd.'
}

if (-not $Compiler) {
    $jengaCommand = Get-Command $Jenga -ErrorAction SilentlyContinue
    if ($jengaCommand) {
        $toolDirectory = Split-Path -Parent $jengaCommand.Source
        $candidate = Join-Path $toolDirectory 'compilers/llvm-mingw/bin/clang++.exe'
        if (Test-Path -LiteralPath $candidate) { $Compiler = $candidate }
    }
}
if (-not $Compiler) {
    $clang = Get-Command clang++ -ErrorAction SilentlyContinue
    if ($clang) { $Compiler = $clang.Source }
}
if (-not $Compiler) { throw 'clang++ introuvable. Passez son chemin avec -Compiler.' }
$originalPath = $env:PATH
$env:PATH = (Split-Path -Parent $Compiler) + ';' + $env:PATH

Push-Location $root
$testDir = Join-Path ([IO.Path]::GetTempPath()) ('nkref-tests-' + [guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($testDir)
try {
    Write-Host '[1/2] Compilation de NkRef avec Jenga'
    & $Jenga build
    if ($LASTEXITCODE -ne 0) { throw 'La compilation de NkRef a échoué.' }

    Write-Host '[2/2] Compilation et exécution de tous les tests'
    $libraryArguments = @('-Wl,--start-group')
    foreach ($name in @('NKContainers','NKCore','NKMemory','NKMath','NKPlatform')) {
        $libraryArguments += (Join-Path $lib ($name + '.lib'))
    }
    $libraryArguments += '-Wl,--end-group'

    $tests = @(
        @{ Name = 'TestCardTemplate'; Sources = @('tests/TestCardTemplate.cpp','src/NkRef/CardTemplate.cpp'); Libraries = $false },
        @{ Name = 'TestAnnulation'; Sources = @('tests/TestAnnulation.cpp'); Libraries = $true },
        @{ Name = 'TestNkrefCompare'; Sources = @('tests/TestNkrefCompare.cpp'); Libraries = $true },
        @{ Name = 'PrintSheetTest'; Sources = @('tests/PrintSheetTest.cpp','src/NkRef/Austin/PrintSheet.cpp'); Libraries = $false }
    )
    foreach ($test in $tests) {
        $exe = Join-Path $testDir ($test.Name + '.exe')
        $arguments = @('-std=c++17','-I',$root,'-I',(Join-Path $root 'src'),
                       '-I',(Join-Path $kit 'include'))
        foreach ($source in $test.Sources) { $arguments += (Join-Path $root $source) }
        if ($test.Libraries) { $arguments += $libraryArguments }
        & $Compiler @arguments -o $exe
        if ($LASTEXITCODE -ne 0) { throw ('Compilation échouée : ' + $test.Name) }
        & $exe
        if ($LASTEXITCODE -ne 0) { throw ('Test échoué : ' + $test.Name) }
    }

    # Vérification de l’import, son annulation/rétablissement et de la lecture NKRF v1 en v2.
    $exePath = Join-Path $root 'Build/Bin/Debug-Windows/NkRef/NkRef.exe'
    $testData = Join-Path $testDir 'import'
    [void][IO.Directory]::CreateDirectory($testData)
    $pngPath = Join-Path $testData 'pixel.png'
    $oldPath = Join-Path $testData 'ancienne.nkref'
    $savedPath = Join-Path $testData 'import.nkref'
    $roundPath = Join-Path $testData 'relue.nkref'
    $png = [Convert]::FromBase64String('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/aXcAAAAASUVORK5CYII=')
    [IO.File]::WriteAllBytes($pngPath, $png)
    $writer = [IO.BinaryWriter]::new([IO.File]::Create($oldPath))
    try {
        $writer.Write([byte[]]([byte][char]'N',[byte][char]'K',[byte][char]'R',[byte][char]'F'))
        $writer.Write([uint32]1)
        $writer.Write([single]0); $writer.Write([single]0); $writer.Write([single]1)
        $writer.Write([byte[]](1,0,0,0))
        $writer.Write([uint32]1)
        foreach ($value in @(0,0,1,0,1)) { $writer.Write([single]$value) }
        $writer.Write([byte[]](0,0,0,0))
        $writer.Write([uint32]1); $writer.Write([uint32]1)
        $writer.Write([uint32]$png.Length); $writer.Write($png)
        $writer.Write([uint32]0)
    } finally { $writer.Dispose() }

    function Invoke-NkRefSession([string]$Executable, [hashtable]$Settings) {
        $info = [Diagnostics.ProcessStartInfo]::new($Executable)
        $info.WorkingDirectory = Split-Path -Parent $Executable
        $info.UseShellExecute = $false
        $info.CreateNoWindow = $true
        $info.EnvironmentVariables['NK_FENETRE_CACHEE'] = '1'
        $info.EnvironmentVariables['NKREF_RECOVERY_PATH'] = (Join-Path $testDir 'recovery.nkref')
        $info.EnvironmentVariables['NK_AGENT_EXIT'] = '30'
        foreach ($key in $Settings.Keys) { $info.EnvironmentVariables[$key] = $Settings[$key] }
        $process = [Diagnostics.Process]::Start($info)
        if (-not $process.WaitForExit(60000)) {
            $process.Kill()
            throw 'NkRef a dépassé le délai du test.'
        }
        if ($process.ExitCode -ne 0) { throw ('NkRef a échoué : ' + $process.ExitCode) }
        $process.Dispose()
    }
    function Assert-NkRefBoard([string]$Path, [uint32]$ExpectedCount) {
        if (-not (Test-Path -LiteralPath $Path)) { throw ('Fichier absent : ' + $Path) }
        $bytes = [IO.File]::ReadAllBytes($Path)
        if ($bytes.Length -lt 32 -or [Text.Encoding]::ASCII.GetString($bytes,0,4) -ne 'NKRF') {
            throw 'Signature NKRF invalide.'
        }
        if ([BitConverter]::ToUInt32($bytes,4) -ne 2) { throw 'Version NKRF inattendue.' }
        if ([BitConverter]::ToUInt32($bytes,24) -ne $ExpectedCount) { throw 'Nombre images inattendu.' }
    }

    Invoke-NkRefSession $exePath @{ NK_AGENT_IMPORT_PATH = $pngPath; NK_AGENT_IMPORT_HISTORY = '1'; NK_AGENT_SAVEAS = ('10:' + $savedPath) }
    Assert-NkRefBoard $savedPath 1
    [IO.File]::Delete($savedPath)
    Invoke-NkRefSession $exePath @{ NK_AGENT_IMPORT_PATH = $pngPath; NK_AGENT_IMPORT_HISTORY = 'undo'; NK_AGENT_SAVEAS = ('10:' + $savedPath) }
    Assert-NkRefBoard $savedPath 0
    [IO.File]::Delete($savedPath)
    Invoke-NkRefSession $exePath @{ NK_AGENT_IMPORT_PATH = $pngPath; NK_AGENT_IMPORT_HISTORY = 'redo'; NK_AGENT_SAVEAS = ('10:' + $savedPath) }
    Assert-NkRefBoard $savedPath 1
    $redoBytes = [IO.File]::ReadAllBytes($savedPath)
    $sourceStart = 64
    if ($redoBytes.Length -lt $sourceStart + $png.Length -or
        [BitConverter]::ToUInt32($redoBytes,$sourceStart - 4) -ne $png.Length -or
        [Convert]::ToBase64String($redoBytes,$sourceStart,$png.Length) -ne [Convert]::ToBase64String($png)) {
        throw 'Le rétablissement n-a pas conservé l-image source.'
    }
    [IO.File]::Delete($savedPath)
    Invoke-NkRefSession $exePath @{ NK_AGENT_DEPOT = ('2:100:100:' + $pngPath); NK_AGENT_IMPORT_HISTORY = 'undo'; NK_AGENT_SAVEAS = ('10:' + $savedPath) }
    Assert-NkRefBoard $savedPath 0
    [IO.File]::Delete($savedPath)
    Invoke-NkRefSession $exePath @{ NK_AGENT_DEPOT = ('2:100:100:' + $pngPath); NK_AGENT_IMPORT_HISTORY = 'redo'; NK_AGENT_SAVEAS = ('10:' + $savedPath) }
    Assert-NkRefBoard $savedPath 1
    Invoke-NkRefSession $exePath @{ NK_AGENT_OPEN = ('5:' + $oldPath); NK_AGENT_SAVEAS = ('12:' + $roundPath) }
    Assert-NkRefBoard $roundPath 1
    $oldBytes = [IO.File]::ReadAllBytes($oldPath)
    $newBytes = [IO.File]::ReadAllBytes($roundPath)
    # Le contenu v1 après l'en-tête reste identique. L'extension v2
    # contient le nombre de gabarits et un gabarit désactivé par image.
    if ($newBytes.Length -ne $oldBytes.Length + 61 -or
        [Convert]::ToBase64String($oldBytes,8,$oldBytes.Length-8) -ne
        [Convert]::ToBase64String($newBytes,8,$oldBytes.Length-8) -or
        [BitConverter]::ToUInt32($newBytes,$oldBytes.Length) -ne 1 -or
        $newBytes[$oldBytes.Length+4] -ne 0) {
        throw 'Conversion v1 vers v2 incorrecte.'
    }
    Write-Output 'Réussite : import, annulation, rétablissement, glisser-déposer et conversion NKRF v1 vers v2.'
    Write-Output 'Tous les tests ont été compilés et exécutés par scripts/non_regression.ps1.'
    }


finally {
    Pop-Location
}

