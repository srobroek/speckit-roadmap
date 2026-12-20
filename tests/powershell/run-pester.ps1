# Runs the load-config Pester suite. Pester 5 is required; the Windows runner only has the
# inbox Pester 3. CI passes -InstallPester to install Pester 5 for the current user.
# Without it, a machine lacking Pester 5 skips the suite rather than changing the
# developer's PowerShell modules.
param([switch]$InstallPester)
$ErrorActionPreference = 'Stop'
if (-not (Get-Module -ListAvailable -Name Pester | Where-Object { $_.Version -ge [version]'5.0.0' })) {
    if (-not $InstallPester) {
        Write-Host 'Pester 5 not installed - skipping (CI installs it with -InstallPester)'
        exit 0
    }
    Install-Module -Name Pester -Scope CurrentUser -Force -SkipPublisherCheck -MinimumVersion 5.0.0
}
Import-Module Pester -MinimumVersion 5.0.0
$cfg = New-PesterConfiguration
$cfg.Run.Path = Join-Path $PSScriptRoot 'load-config.Tests.ps1'
$cfg.Run.Exit = $true
$cfg.TestDrive.Enabled = $false
$cfg.Output.Verbosity = 'Detailed'
Invoke-Pester -Configuration $cfg
