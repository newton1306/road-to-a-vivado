# Run all self-checking testbenches using Vivado Simulator (xvlog/xelab/xsim)
param(
    [string]$VivadoBin = "D:\Vivado\2024.2\bin",
    [string]$SimWork = "D:\vivado_tmp\road_sim"
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$TempDir = "D:\vivado_tmp"

New-Item -ItemType Directory -Force -Path $TempDir, $SimWork | Out-Null
$env:TEMP = $TempDir
$env:TMP  = $TempDir
[Environment]::CurrentDirectory = $SimWork
Set-Location $SimWork

# Stage .mem initialization files into SimWork
Copy-Item "$RepoRoot\rtl\*.mem" $SimWork -Force

$rtlFiles = Get-ChildItem "$RepoRoot\rtl\*.v" | ForEach-Object { $_.FullName }
& "$VivadoBin\xvlog.bat" @rtlFiles | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "FAIL_RTL_COMPILE"
    exit 1
}

$tbFiles = Get-ChildItem "$RepoRoot\tb\tb_*.v" | Sort-Object Name
$fail = 0
foreach ($tb in $tbFiles) {
    $name = [System.IO.Path]::GetFileNameWithoutExtension($tb.Name)
    $mod = $name -replace '^tb_', ''
    $snap = "snap_$mod"
    & "$VivadoBin\xvlog.bat" $tb.FullName | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "FAIL ${mod}: xvlog compile error"
        $fail = 1
        continue
    }
    & "$VivadoBin\xelab.bat" --O0 --debug off --mt off $name -s $snap | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "FAIL ${mod}: xelab error"
        $fail = 1
        continue
    }
    $out = & "$VivadoBin\xsim.bat" $snap -runall 2>&1 | Out-String
    if ($out -match "(?m)^PASS $mod\b") {
        Write-Host "PASS $mod"
    } else {
        $reason = ($out -split "`r?`n" | Where-Object { $_ -match "^FAIL" } | Select-Object -First 1)
        if (-not $reason) { $reason = "no PASS line" }
        Write-Host "FAIL ${mod}: $reason"
        $fail = 1
    }
}

exit $fail
