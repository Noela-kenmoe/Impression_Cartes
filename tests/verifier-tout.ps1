$ErrorActionPreference = 'Stop'
& (Join-Path $PSScriptRoot 'verifier-import.ps1')
if (-not $?) { throw 'Verification failed' }