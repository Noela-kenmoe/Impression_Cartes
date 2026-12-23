param([string]$Compiler)
$ErrorActionPreference = 'Stop'
if (-not $Compiler) {
    $jenga = Get-Command jenga -ErrorAction SilentlyContinue
    if ($jenga) {
        $candidate = Join-Path (Split-Path -Parent $jenga.Source) 'compilers/llvm-mingw/bin/clang++.exe'
        if (Test-Path -LiteralPath $candidate) { $Compiler = $candidate }
    }
}
if (-not $Compiler) {
    $clang = Get-Command clang++ -ErrorAction SilentlyContinue
    if ($clang) { $Compiler = $clang.Source }
}
if (-not $Compiler) { throw 'Compilateur C++ introuvable. Fournissez -Compiler avec le chemin de clang++.' }
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$exe = Join-Path ([IO.Path]::GetTempPath()) ('nkref-print-' + [guid]::NewGuid().ToString('N') + '.exe')
try {
    & $Compiler -std=c++17 -I (Join-Path $root 'src') (Join-Path $PSScriptRoot 'PrintSheetTest.cpp') (Join-Path $root 'src/NkRef/Austin/PrintSheet.cpp') -o $exe
    if ($LASTEXITCODE -ne 0) { throw 'Compilation du test de feuille échouée.' }
    & $exe
    if ($LASTEXITCODE -ne 0) { throw ('Test de feuille échoué, cas ' + $LASTEXITCODE) }
    Write-Output 'Réussite : placement A4/A3 et traits de coupe.'
} finally {
    if ([IO.File]::Exists($exe)) { [IO.File]::Delete($exe) }
}