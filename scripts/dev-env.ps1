# Dot-source before building on Windows:  . .\scripts\dev-env.ps1
# Puts Rust and Strawberry Perl on PATH. Perl is needed to build the vendored OpenSSL used by
# SQLCipher (Git's bundled Perl is not sufficient).
$rustBin = "$env:USERPROFILE\.cargo\bin"
$rustCargo = Get-Item "$rustBin\cargo.exe" -ErrorAction SilentlyContinue
if (-not $rustCargo -or $rustCargo.Length -eq 0) {
    $rustInstall = Get-ChildItem "$env:ProgramFiles\Rust stable MSVC *\bin\cargo.exe" -ErrorAction SilentlyContinue |
        Where-Object Length -gt 0 |
        Sort-Object FullName -Descending |
        Select-Object -First 1
    if ($rustInstall) {
        $rustBin = Split-Path $rustInstall.FullName -Parent
    }
}
$env:Path = "C:\Strawberry\perl\bin;$rustBin;$env:Path"

if (-not (Get-Command cargo -ErrorAction SilentlyContinue)) {
    throw "Cargo is not installed. Install Rust stable (MSVC) from https://rustup.rs/ and reopen the terminal."
}

if (-not (Test-Path "C:\Strawberry\perl\bin\perl.exe")) {
    throw "Strawberry Perl is required for the vendored OpenSSL build."
}
