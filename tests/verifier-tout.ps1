param([string]$Compiler)
$ErrorActionPreference = 'Stop'
& (Join-Path $PSScriptRoot 'verifier-import.ps1')
& (Join-Path $PSScriptRoot 'verifier-impression.ps1') -Compiler $Compiler
& (Join-Path $PSScriptRoot 'verifier-equipe.ps1') -Compiler $Compiler
Write-Output 'Tous les tests de cette suite ont réussi.'