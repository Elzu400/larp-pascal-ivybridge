param([string]$Cible = "$PSScriptRoot\..\target-larp", [string]$Sortie = "$PSScriptRoot\..\paquet\bin\larp.exe", [string]$Cpu = 'ivybridge')
# Compile larp.exe (release) depuis larp\ du depot. Prerequis : Rust (rustup ; la version vient de
# larp\rust-toolchain.toml), Visual Studio Build Tools (C++), Windows SDK (dxc.exe).
# -Cpu : x86-64-v2 par defaut (tout processeur depuis ~2009) ; "native" pour ton seul PC.
# Les chemins locaux (profil, depot, dossier cible) sont remplaces dans l'exe : aucun nom d'utilisateur dedans.
$ErrorActionPreference = 'Stop'
$src = (Resolve-Path "$PSScriptRoot\..\larp").Path
# larp grave le dossier de ses sources dans l'exe (env!("CARGO_MANIFEST_DIR"), hors remap) : pas de depot sous le profil.
if ($src -match '\\Users\\') { throw "Depot sous ton profil ($src) : son chemin finirait dans l'exe. Clone-le ailleurs (ex. C:\gtx10)." }
New-Item -ItemType Directory -Force $Cible, (Split-Path $Sortie) | Out-Null
$Cible = (Resolve-Path $Cible).Path
$cargoHome = if ($env:CARGO_HOME) { $env:CARGO_HOME } else { "$env:USERPROFILE\.cargo" }
$rustupHome = if ($env:RUSTUP_HOME) { $env:RUSTUP_HOME } else { "$env:USERPROFILE\.rustup" }
$env:PATH = "$cargoHome\bin;$env:PATH"
$env:RUSTFLAGS = "-C target-cpu=$Cpu --remap-path-prefix=$cargoHome=/cargo --remap-path-prefix=$rustupHome=/rustup --remap-path-prefix=$src=/src --remap-path-prefix=$Cible=/target -C link-arg=/PDBALTPATH:%_PDB%"
$env:CARGO_PROFILE_RELEASE_LTO = 'fat'
$env:CARGO_PROFILE_RELEASE_CODEGEN_UNITS = '1'
if (-not $env:DXC) {
  $env:DXC = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\bin\*\x64\dxc.exe" -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | Select-Object -First 1 -ExpandProperty FullName
}
if (-not $env:DXC) { throw 'dxc.exe introuvable : installer le Windows SDK ou poser $env:DXC.' }
$env:LARP_DXC_JOBS = '2'
$env:CARGO_TARGET_DIR = $Cible
Push-Location $src
try {
  $t = Get-Date
  cmd /c "cargo build --release -p larp 2>&1" | Select-Object -Last 15
  if ($LASTEXITCODE) { throw "cargo : code $LASTEXITCODE" }
  Copy-Item (Join-Path $Cible 'release\larp.exe') $Sortie -Force
  '{0}  {1:N1} Mo -> {2}  ({3:N1} min)' -f (Get-FileHash $Sortie -Algorithm SHA256).Hash.Substring(0, 12), ((Get-Item $Sortie).Length / 1MB), $Sortie, ((Get-Date) - $t).TotalMinutes
} finally { Pop-Location }
& "$PSScriptRoot\scan-perso.ps1" -Chemins $Sortie
