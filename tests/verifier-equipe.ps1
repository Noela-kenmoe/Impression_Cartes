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
if (-not $Compiler) { throw 'Fournir le chemin de clang++ avec -Compiler.' }
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$kit = Join-Path $root 'Kits/NKCanvasReseau'
$lib = Join-Path $kit 'lib/Debug-Windows'
$dir = Join-Path ([IO.Path]::GetTempPath()) ('nkref-equipe-' + [guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($dir)
$libs = @('-Wl,--start-group')
foreach ($name in @('NKContainers','NKCore','NKMemory','NKMath','NKPlatform')) {
    $libs += (Join-Path $lib ($name + '.lib'))
}
$libs += '-Wl,--end-group'
Push-Location $root
try {
    foreach ($name in @('TestCardTemplate','TestAnnulation','TestNkrefCompare')) {
        $exe = Join-Path $dir ($name + '.exe')
        $argsCompile = @('-std=c++17','-I',$root,'-I',(Join-Path $root 'src'),
                         '-I',(Join-Path $kit 'include'),(Join-Path $root ('tests/' + $name + '.cpp')))
        if ($name -eq 'TestCardTemplate') {
            $argsCompile += (Join-Path $root 'src/NkRef/CardTemplate.cpp')
        } else {
            $argsCompile += $libs
        }
        & $Compiler @argsCompile -o $exe
        if ($LASTEXITCODE -ne 0) { throw ('Compilation échouée : ' + $name) }
        & $exe
        if ($LASTEXITCODE -ne 0) { throw ('Test échoué : ' + $name) }
    }
} finally {
    Pop-Location
    foreach ($name in @('TestCardTemplate','TestAnnulation','TestNkrefCompare')) {
        $exe = Join-Path $dir ($name + '.exe')
        if ([IO.File]::Exists($exe)) { [IO.File]::Delete($exe) }
    }
    [IO.Directory]::Delete($dir)
}