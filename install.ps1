# Installs verx on Windows, and Blood if it is not there and you agree.
#
#   irm https://verx.app/install.ps1 | iex
#
# VERX_VERSION, VERX_HOME, VERX_YES and VERX_FROM are as in install.sh.
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

# A server that is busy for a moment is asked again; Windows' own PowerShell has no word for that.
function Get-Again($from, $OutFile) {
    for ($i = 1; ; $i++) {
        try { Invoke-WebRequest -UseBasicParsing $from -OutFile $OutFile; return } catch { if ($i -ge 4) { throw } }
        Start-Sleep ($i * 3)
    }
}

function Install-Verx {
    $repo = "opraying/verx-toolchain"
    $blood = "0.0.25"
    $archive = "verx-windows-x64.tar.gz"
    function Agreed($what) {
        if ($env:VERX_YES -eq "1") { return $true }
        if (-not [Environment]::UserInteractive -or [Console]::IsInputRedirected) { return $false }
        return (Read-Host "$what [Y/n]") -match '^(|y|yes)$'
    }
    function Fetch($name, $to) {
        if ($env:VERX_FROM) { Copy-Item -LiteralPath (Join-Path $env:VERX_FROM $name) $to; return }
        $base = if ($env:VERX_VERSION) { "https://github.com/$repo/releases/download/v$($env:VERX_VERSION.TrimStart('v'))" } else { "https://github.com/$repo/releases/latest/download" }
        Get-Again "$base/$name" -OutFile $to
    }
    if (-not [Environment]::Is64BitOperatingSystem) { throw "verx needs a Windows with 64 bits" }
    $place = if ($env:VERX_HOME) { $env:VERX_HOME } else { Join-Path $env:LOCALAPPDATA "Programs\verx" }
    $work = Join-Path ([IO.Path]::GetTempPath()) ("verx-" + [guid]::NewGuid().ToString("n"))
    New-Item -ItemType Directory $work | Out-Null
    try {
        Write-Host "fetching verx for windows-x64"
        Fetch "SHA256SUMS" "$work\SHA256SUMS"
        Fetch $archive "$work\$archive"
        $line = Get-Content "$work\SHA256SUMS" | Where-Object { ($_ -split '\s+')[1].TrimStart('*') -eq $archive } | Select-Object -First 1
        if (-not $line) { throw "SHA256SUMS does not name $archive" }
        if (($line -split '\s+')[0] -ne (Get-FileHash -Algorithm SHA256 "$work\$archive").Hash.ToLowerInvariant()) { throw "$archive is not what SHA256SUMS says: nothing was installed" }
        # That of Windows, not that of Git, which takes C: for the name of a machine.
        & "$env:SystemRoot\System32\tar.exe" -xzf "$work\$archive" -C $work verx.exe
        if ($LASTEXITCODE) { throw "$archive cannot be unpacked" }
        $version = & "$work\verx.exe" --version
        if ($LASTEXITCODE) { throw "verx does not run on this machine: nothing was installed" }
        New-Item -ItemType Directory -Force $place | Out-Null
        # One that runs cannot be written over, but it can be moved away.
        Get-ChildItem $place -Filter "verx.old-*" | Remove-Item -Force -ErrorAction SilentlyContinue
        if (Test-Path "$place\verx.exe") { Move-Item "$place\verx.exe" ("$place\verx.old-" + [guid]::NewGuid().ToString("n")) }
        Move-Item "$work\verx.exe" "$place\verx.exe"
        Write-Host "verx $version is in $place"

        if (-not (Get-Command blood -ErrorAction SilentlyContinue) -and -not (Test-Path "$env:LOCALAPPDATA\Programs\Blood\bin\blood.exe")) {
            if (Agreed "verx compiles with Blood, which is not here. Install Blood $blood?") {
                Get-Again "https://raw.githubusercontent.com/anomalyco/blood/v$blood/tools/install/install.ps1" -OutFile "$work\blood.ps1"
                & "$work\blood.ps1" -Version $blood
            } else { Write-Host "Blood is still missing. How to install it: https://github.com/anomalyco/blood#get-started" }
        }
        $user = [Environment]::GetEnvironmentVariable("Path", "User")
        if (($user -split ';') -notcontains $place) {
            if (Agreed "Put verx on your PATH?") { [Environment]::SetEnvironmentVariable("Path", ((@($place, $user) | Where-Object { $_ }) -join ';'), "User") } else { Write-Host "Put $place on your PATH." }
        }
        $env:Path = "$place;$env:Path"
        Write-Host ""
        Write-Host "What is still missing for building apps:  verx doctor"
    } finally { Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue }
}

Install-Verx
