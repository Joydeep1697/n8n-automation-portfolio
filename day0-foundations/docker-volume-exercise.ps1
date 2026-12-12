# Proves that container data survives deletion only when a volume is mounted.
# Run in PowerShell with Docker Desktop running:  .\docker-volume-exercise.ps1
$ErrorActionPreference = "Continue"

function Test-Case($label, $volumeArgs) {
    Write-Host "`n=== $label ===" -ForegroundColor Cyan
    docker rm -f pg-test 2>$null | Out-Null
    docker run -d --name pg-test -e POSTGRES_PASSWORD=test @volumeArgs postgres:16-alpine | Out-Null
    Start-Sleep -Seconds 6
    docker exec pg-test psql -U postgres -c "CREATE TABLE leads(name text); INSERT INTO leads VALUES ('Priya');" | Out-Null

    Write-Host "Deleting the container..."
    docker rm -f pg-test | Out-Null
    docker run -d --name pg-test -e POSTGRES_PASSWORD=test @volumeArgs postgres:16-alpine | Out-Null
    Start-Sleep -Seconds 6

    $out = docker exec pg-test psql -U postgres -tAc "SELECT name FROM leads;" 2>$null
    if ($out -match "Priya") { Write-Host "Survived: data is still there" -ForegroundColor Green }
    else { Write-Host "Gone: the table disappeared with the container" -ForegroundColor Yellow }
    docker rm -f pg-test | Out-Null
}

Test-Case "Without a volume" @()
Test-Case "With a named volume" @("-v", "pg-test-data:/var/lib/postgresql/data")

docker volume rm pg-test-data | Out-Null
Write-Host "`nCleaned up. Lesson: n8n and Postgres must always have volumes, or a restart can wipe your workflows."
