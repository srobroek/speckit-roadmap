# Runs the load-config Pester suite. Pester 5 is required; the Windows runner only has the
# inbox Pester 3. CI passes -InstallPester: it installs the pinned version below for the
# current user, and caches it under that version. Without the switch, a machine lacking
# Pester 5 skips the suite rather than changing the developer's PowerShell modules, and a
# developer's own Pester 5 is used as it is.
param([switch]$InstallPester)
$ErrorActionPreference = 'Stop'
$pinnedPester = [version]'5.9.2'
$pester5 = Get-Module -ListAvailable -Name Pester | Where-Object { $_.Version -ge [version]'5.0.0' }
if ($InstallPester) {
    if (-not ($pester5 | Where-Object { $_.Version -eq $pinnedPester })) {
        Install-Module -Name Pester -Scope CurrentUser -Force -SkipPublisherCheck -RequiredVersion $pinnedPester
    }
    Import-Module Pester -RequiredVersion $pinnedPester
} elseif ($pester5) {
    Import-Module Pester -MinimumVersion 5.0.0
} else {
    Write-Host 'Pester 5 not installed - skipping (CI installs it with -InstallPester)'
    exit 0
}
$cfg = New-PesterConfiguration
$cfg.Run.Path = Join-Path $PSScriptRoot 'load-config.Tests.ps1'
$cfg.Run.Exit = $true
$cfg.TestDrive.Enabled = $false
$cfg.Output.Verbosity = 'Detailed'
Invoke-Pester -Configuration $cfg
