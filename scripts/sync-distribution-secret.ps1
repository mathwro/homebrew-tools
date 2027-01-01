#Requires -Version 7.0
[CmdletBinding(DefaultParameterSetName = 'Single')]
param(
    [Parameter(Mandatory, Position = 0, ParameterSetName = 'Single')]
    [ValidatePattern('^[a-z0-9]+(-[a-z0-9]+)*$')]
    [string] $Package,

    [Parameter(Mandatory, ParameterSetName = 'All')]
    [switch] $All
)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false

# Resolve every destination before reading the vault or changing any secrets.
$repositories = foreach ($file in Get-ChildItem "$PSScriptRoot/../packages" -File -Filter '*.yml' | Sort-Object Name) {
    if (-not $All -and $file.BaseName -ne $Package) { continue }
    $definition = Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json
    if ($definition.package -isnot [string] -or $definition.package -cne $file.BaseName -or
        $definition.repository -isnot [string] -or $definition.repository -cnotmatch '\Amathwro/[A-Za-z0-9_-][A-Za-z0-9_.-]{0,99}\z') {
        throw "Invalid package or source repository in $($file.Name)."
    }
    $definition.repository
}
if (-not $repositories) { throw 'No matching package in packages/*.yml.' }

bw sync --nointeraction | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'Bitwarden sync failed. Check your CLI login and unlock the vault.' }
$pat = bw get password 'GitHub Distribution Dispatch' --nointeraction
if ($LASTEXITCODE -ne 0 -or $pat -isnot [string] -or $pat -cnotmatch '\Agithub_pat_[A-Za-z0-9_]+\z') {
    throw 'Expected one fine-grained PAT in the GitHub Distribution Dispatch login in Bitwarden.'
}

# Validate the PAT separately; gh must keep using the operator's own credentials.
$user = Invoke-RestMethod https://api.github.com/user -Authentication Bearer -Token (ConvertTo-SecureString $pat -AsPlainText -Force)
if ($user.login -ne 'mathwro') { throw 'The distribution PAT must belong to mathwro.' }

foreach ($repository in $repositories) {
    $pat | gh secret set DISTRIBUTION_DISPATCH_TOKEN --repo "github.com/$repository" --app actions
    if ($LASTEXITCODE -ne 0) { throw "Could not set the secret on $repository. Sync stopped." }
    Write-Output "Updated DISTRIBUTION_DISPATCH_TOKEN on $repository."
}
