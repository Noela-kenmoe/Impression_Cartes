param([string]$Jenga = 'jenga', [string]$Compiler)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Push-Location $root
try {
    & $Jenga build
    if ($LASTEXITCODE -ne 0) { throw 'La compilation Jenga a échoué.' }
    & (Join-Path $root 'tests/verifier-tout.ps1') -Compiler $Compiler
} finally {
    Pop-Location
}