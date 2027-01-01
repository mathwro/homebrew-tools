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

function Get-DistributionToken {
    $status = bw status --nointeraction | ConvertFrom-Json
    if ($LASTEXITCODE -ne 0) { throw 'Could not check Bitwarden CLI status.' }
    $auth = switch ($status.status) {
        'unauthenticated' { 'login' }
        'locked' { 'unlock' }
        'unlocked' { $null }
        default { throw 'Unknown Bitwarden CLI status.' }
    }

    $cleanup = $null
    try {
        if ($auth) {
            $session = bw $auth --raw
            if ($LASTEXITCODE -ne 0) { throw "Bitwarden $auth failed." }
            $cleanup = if ($auth -eq 'login') { 'logout' } else { 'lock' }
            if ($session -isnot [string] -or [string]::IsNullOrWhiteSpace($session)) {
                throw "Bitwarden $auth did not return a session key."
            }
            $env:BW_SESSION = $session
        }

        bw sync --nointeraction | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'Bitwarden sync failed.' }
        # bw get rejects ambiguous searches, but a single match can be a substring.
        $name = 'GitHub Distribution Dispatch'
        $raw = bw get item $name --nointeraction
        if ($LASTEXITCODE -ne 0) { throw "Could not resolve a unique Bitwarden item named '$name'." }
        try {
            $item = $raw | ConvertFrom-Json
        } catch {
            throw 'Invalid Bitwarden item response.'
        }
        if ($item -isnot [pscustomobject] -or $item.name -cne $name -or $item.type -ne 1) {
            throw "Expected a Bitwarden Login named exactly '$name'."
        }
        $token = $item.login.password
        if ($token -isnot [string] -or $token -cnotmatch '\Agithub_pat_[A-Za-z0-9_]+\z') {
            throw 'Expected one fine-grained PAT in the GitHub Distribution Dispatch login in Bitwarden.'
        }
        return $token
    } finally {
        if ($cleanup) {
            bw $cleanup --nointeraction | Out-Null
            if ($LASTEXITCODE -ne 0) { throw "Bitwarden $cleanup failed. Run 'bw $cleanup' manually." }
        }
    }
}

$previousSession = $env:BW_SESSION
try {
    $pat = Get-DistributionToken
    # Keep even a caller-owned vault session out of gh's environment.
    Remove-Item Env:BW_SESSION -ErrorAction SilentlyContinue
    $user = Invoke-RestMethod https://api.github.com/user -Authentication Bearer -Token (ConvertTo-SecureString $pat -AsPlainText -Force)
    if ($user.login -ne 'mathwro') { throw 'The distribution PAT must belong to mathwro.' }

    foreach ($repository in $repositories) {
        $pat | gh secret set DISTRIBUTION_DISPATCH_TOKEN --repo "github.com/$repository" --app actions
        if ($LASTEXITCODE -ne 0) { throw "Could not set the secret on $repository. Sync stopped." }
        Write-Output "Updated DISTRIBUTION_DISPATCH_TOKEN on $repository."
    }
} finally {
    $pat = $null
    $env:BW_SESSION = $previousSession
}
