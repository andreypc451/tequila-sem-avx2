# Gera dist\tequila-no-avx2-win64.zip (CPUs sem AVX2, ex.: Ivy Bridge).
# Precisa de: Rust (rustup), Visual Studio Build Tools (C++), Windows SDK, Node.js e pnpm.
param([string]$UpdateRepo = 'desativado/tequila-no-avx2')
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent

function Run([string]$dir, [scriptblock]$cmd) {
    Push-Location $dir
    try { & $cmd; if ($LASTEXITCODE -ne 0) { throw "Falhou: $cmd" } } finally { Pop-Location }
}

if (-not $env:DXC) {
    $dxc = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\bin\*\x64\dxc.exe" -ErrorAction SilentlyContinue |
        Sort-Object { [version]$_.Directory.Parent.Name } | Select-Object -Last 1
    if (-not $dxc) { throw 'dxc.exe nao encontrado: instale o Windows SDK ou defina $env:DXC.' }
    $env:DXC = $dxc.FullName
}

# Impede o launcher de "atualizar" para o Tequila oficial, que exige AVX2.
$env:TEQUILA_UPDATE_REPO = $UpdateRepo
$env:CARGO_ENCODED_RUSTFLAGS = $null
$env:CARGO_TARGET_DIR = $null
$target = 'x86_64-pc-windows-msvc'

Run "$repo\launcher" { pnpm install --frozen-lockfile }
Run "$repo\launcher" { pnpm build }
$env:RUSTFLAGS = '-C target-cpu=ivybridge'
$env:CARGO_PROFILE_RELEASE_CODEGEN_UNITS = '1'
Run $repo { cargo build --release --locked -p larp --target $target }
$env:RUSTFLAGS = $null
$env:CARGO_PROFILE_RELEASE_CODEGEN_UNITS = $null
Run "$repo\launcher\src-tauri" { cargo build --release --locked --target $target }

$out = "$repo\dist\tequila-no-avx2-win64"
if (Test-Path $out) { Remove-Item $out -Recurse -Force }
New-Item -ItemType Directory "$out\scripts", "$out\shader-replace", "$out\licenses" | Out-Null
Copy-Item "$repo\target\$target\release\tequila.exe", "$repo\launcher\src-tauri\target\$target\release\tequila-launcher.exe" $out
Copy-Item "$repo\LICENSE", "$repo\README.md", "$repo\CHANGELOG.md", "$repo\IVYBRIDGE.md" $out
Copy-Item "$repo\scripts\get-runtimes.ps1" "$out\scripts"
Copy-Item "$repo\crates\larp-gpu\d3d12ma\LICENSE.txt" "$out\licenses\D3D12MA-LICENSE.txt"
Copy-Item "$repo\crates\larp-gpu\d3d12ma\NOTICES.txt" "$out\licenses\D3D12MA-NOTICES.txt"
Copy-Item "$repo\crates\larp-ultrawide\CREDITS.txt" "$out\licenses\VI-Ultrawide-CREDITS.txt"
Copy-Item "$repo\target\shader-replace\*" "$out\shader-replace"
Compress-Archive -Path $out -DestinationPath "$out.zip" -Force
Write-Host "Pronto: $out.zip"
