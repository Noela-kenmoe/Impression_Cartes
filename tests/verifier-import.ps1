param(
    [string]$Exe = (Join-Path $PSScriptRoot '..\Build\Bin\Debug-Windows\NkRef\NkRef.exe')
)
$ErrorActionPreference = 'Stop'
$exePath = (Resolve-Path -LiteralPath $Exe).Path
$testDir = Join-Path ([System.IO.Path]::GetTempPath()) ('nkref-test-' + [guid]::NewGuid().ToString('N'))
[void][System.IO.Directory]::CreateDirectory($testDir)
$pngPath = Join-Path $testDir 'pixel.png'
$oldPath = Join-Path $testDir 'ancienne.nkref'
$savedPath = Join-Path $testDir 'import.nkref'
$roundPath = Join-Path $testDir 'relue.nkref'
$png = [Convert]::FromBase64String('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/aXcAAAAASUVORK5CYII=')
[System.IO.File]::WriteAllBytes($pngPath, $png)
# Planche de référence NKRF v1 contenant une image.
$writer = [System.IO.BinaryWriter]::new([System.IO.File]::Create($oldPath))
try {
    $writer.Write([byte[]]([byte][char]'N',[byte][char]'K',[byte][char]'R',[byte][char]'F'))
    $writer.Write([uint32]1)
    $writer.Write([single]0); $writer.Write([single]0); $writer.Write([single]1)
    $writer.Write([byte[]](1,0,0,0))
    $writer.Write([uint32]1)
    foreach ($v in @(0,0,1,0,1)) { $writer.Write([single]$v) }
    $writer.Write([byte[]](0,0,0,0))
    $writer.Write([uint32]1); $writer.Write([uint32]1)
    $writer.Write([uint32]$png.Length); $writer.Write($png)
    $writer.Write([uint32]0)
} finally { $writer.Dispose() }
function Invoke-NkRefSession([hashtable]$Settings) {
    $info = [System.Diagnostics.ProcessStartInfo]::new($exePath)
    $info.WorkingDirectory = Split-Path -Parent $exePath
    $info.UseShellExecute = $false
    $info.CreateNoWindow = $true
    $info.EnvironmentVariables['NK_FENETRE_CACHEE'] = '1'
    $info.EnvironmentVariables['NK_AGENT_EXIT'] = '30'
    foreach ($key in $Settings.Keys) { $info.EnvironmentVariables[$key] = $Settings[$key] }
    $process = [System.Diagnostics.Process]::Start($info)
    if (-not $process.WaitForExit(60000)) {
        $process.Kill()
        throw "NkRef timeout."
    }
    if ($process.ExitCode -ne 0) { throw ('NkRef : code ' + $process.ExitCode) }
    $process.Dispose()
}
function Assert-Board([string]$Path, [uint32]$Expected) {
    if (-not (Test-Path -LiteralPath $Path)) { throw ('Fichier absent : ' + $Path) }
    $bytes = [System.IO.File]::ReadAllBytes($Path)
    if ($bytes.Length -lt 32 -or [Text.Encoding]::ASCII.GetString($bytes,0,4) -ne 'NKRF') {
        throw 'Signature invalide.'
    }
    if ([BitConverter]::ToUInt32($bytes,4) -ne 1) { throw 'Version inattendue.' }
    if ([BitConverter]::ToUInt32($bytes,24) -ne $Expected) { throw 'Nombre d images inattendu.' }
}
try {
    Invoke-NkRefSession @{ NK_AGENT_IMPORT_PATH = $pngPath; NK_AGENT_IMPORT_HISTORY = '1'; NK_AGENT_SAVEAS = ('10:' + $savedPath) }
    Assert-Board $savedPath 1
    [IO.File]::Delete($savedPath)
    Invoke-NkRefSession @{ NK_AGENT_IMPORT_PATH = $pngPath; NK_AGENT_IMPORT_HISTORY = 'undo'; NK_AGENT_SAVEAS = ('10:' + $savedPath) }
    Assert-Board $savedPath 0
    [IO.File]::Delete($savedPath)
    Invoke-NkRefSession @{ NK_AGENT_IMPORT_PATH = $pngPath; NK_AGENT_IMPORT_HISTORY = 'redo'; NK_AGENT_SAVEAS = ('10:' + $savedPath) }
    Assert-Board $savedPath 1
    $redoBytes = [IO.File]::ReadAllBytes($savedPath)
    $sourceStart = 28 + 20 + 4 + 8 + 4
    if ($redoBytes.Length -lt $sourceStart + $png.Length) { throw 'Image rétablie incomplète.' }
    if ([BitConverter]::ToUInt32($redoBytes, $sourceStart - 4) -ne $png.Length) { throw 'Taille de source incorrecte.' }
    if ([Convert]::ToBase64String($redoBytes, $sourceStart, $png.Length) -ne [Convert]::ToBase64String($png)) {
        throw 'Source retablie differente.'
    }
    [IO.File]::Delete($savedPath)
    Invoke-NkRefSession @{ NK_AGENT_DEPOT = ('2:100:100:' + $pngPath); NK_AGENT_IMPORT_HISTORY = 'undo'; NK_AGENT_SAVEAS = ('10:' + $savedPath) }
    Assert-Board $savedPath 0
    [IO.File]::Delete($savedPath)
    Invoke-NkRefSession @{ NK_AGENT_DEPOT = ('2:100:100:' + $pngPath); NK_AGENT_IMPORT_HISTORY = 'redo'; NK_AGENT_SAVEAS = ('10:' + $savedPath) }
    Assert-Board $savedPath 1
    Invoke-NkRefSession @{ NK_AGENT_OPEN = ('5:' + $oldPath); NK_AGENT_SAVEAS = ('12:' + $roundPath) }
    Assert-Board $roundPath 1
    if ([Convert]::ToBase64String([IO.File]::ReadAllBytes($oldPath)) -ne [Convert]::ToBase64String([IO.File]::ReadAllBytes($roundPath))) {
        throw 'La planche v1 a changé après lecture et sauvegarde.'
    }
    Write-Output 'Réussite : import, sauvegarde et lecture de la planche v1.'
} finally {
    foreach ($file in @($pngPath,$oldPath,$savedPath,$roundPath)) {
        if ([System.IO.File]::Exists($file)) { [System.IO.File]::Delete($file) }
    }
    [System.IO.Directory]::Delete($testDir)
}