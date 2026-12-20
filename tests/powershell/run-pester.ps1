# Runs the load-config Pester suite. Installs Pester 5 first when the runner only has
# the inbox Pester 3. CI (Windows lane) and `just test-powershell` both call this file.
$ErrorActionPreference = 'Stop'
if (-not (Get-Module -ListAvailable -Name Pester | Where-Object { $_.Version -ge [version]'5.0.0' })) {
    Install-Module -Name Pester -Scope CurrentUser -Force -SkipPublisherCheck -MinimumVersion 5.0.0
}
Import-Module Pester -MinimumVersion 5.0.0
$cfg = New-PesterConfiguration
$cfg.Run.Path = Join-Path $PSScriptRoot 'load-config.Tests.ps1'
$cfg.Run.Exit = $true
$cfg.TestDrive.Enabled = $false
$cfg.Output.Verbosity = 'Detailed'
Invoke-Pester -Configuration $cfg
