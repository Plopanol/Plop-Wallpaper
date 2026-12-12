$ErrorActionPreference = 'Stop'
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
    & cmake -S . -B build -G 'Visual Studio 18 2026' -A x64
    if ($LASTEXITCODE -ne 0) { throw 'La configuration CMake a échoué.' }
    & cmake --build build --config Debug --target PlopWallpaper
    if ($LASTEXITCODE -ne 0) { throw 'La compilation a échoué.' }
    & .\build\Debug\PlopWallpaper.exe
}
finally { Pop-Location }
