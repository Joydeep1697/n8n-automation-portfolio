# Windows PowerShell version of generate-secrets.sh
# Fills POSTGRES_PASSWORD and N8N_ENCRYPTION_KEY in .env with random values. Run once.
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")

if (-not (Test-Path ".env")) { Copy-Item ".env.example" ".env" }

$envText = Get-Content ".env" -Raw
if ($envText -notmatch "(?m)^N8N_ENCRYPTION_KEY=change-me\r?$") {
    Write-Host ".env already has an encryption key. Not changing it."
    exit 0
}

function New-Secret {
    $bytes = New-Object byte[] 24
    [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
    -join ($bytes | ForEach-Object { $_.ToString("x2") })
}

$envText = $envText -replace "(?m)^POSTGRES_PASSWORD=change-me(\r?)$", ("POSTGRES_PASSWORD=" + (New-Secret) + '$1')
$envText = $envText -replace "(?m)^N8N_ENCRYPTION_KEY=change-me(\r?)$", ("N8N_ENCRYPTION_KEY=" + (New-Secret) + '$1')
[System.IO.File]::WriteAllText((Join-Path (Get-Location) ".env"), $envText)
Write-Host "Secrets written to .env. Back this file up somewhere safe."
