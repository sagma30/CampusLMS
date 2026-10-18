# ==============================================================================
# Campus LMS - Defensive Test Database Management Script
# Target: campuslms_test ONLY via postgres maintenance database
# ==============================================================================
param (
    [ValidateSet("recreate", "verify", "teardown")]
    [string]$Action = "verify"
)

$ErrorActionPreference = "Stop"

$MaintenanceDb = "postgres"
$TargetTestDb = "campuslms_test"
$ProtectedDevDb = "campuslms_dev"
$PgUser = if ($env:SPRING_DATASOURCE_USERNAME) { $env:SPRING_DATASOURCE_USERNAME } else { "postgres" }

# Credential safety bridge: if SPRING_DATASOURCE_PASSWORD is set but PGPASSWORD is not, bridge it for this process
if ($env:SPRING_DATASOURCE_PASSWORD -and -not $env:PGPASSWORD) {
    $env:PGPASSWORD = $env:SPRING_DATASOURCE_PASSWORD
}

Write-Host "=========================================================="
Write-Host "Campus LMS - Test Database Safeguard Manager"
Write-Host "Action: $Action"
Write-Host "Maintenance DB: $MaintenanceDb"
Write-Host "Target Test DB: $TargetTestDb"
Write-Host "Protected DB:   $ProtectedDevDb"
Write-Host "=========================================================="

# Safety Assertion 1: Strict target check
if ($TargetTestDb -ne "campuslms_test") {
    Write-Error "CRITICAL SAFETY ABORT: Target database must be strictly 'campuslms_test'!"
    exit 1
}

# Safety Assertion 2: Verify connectivity to maintenance DB using -w (no interactive hang)
try {
    $connectedDb = psql -U $PgUser -d $MaintenanceDb -w -t -A -c "SELECT current_database();" 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Error "POSTGRESQL_AUTH_REQUIRED: Connection to maintenance DB '$MaintenanceDb' failed.`nDetails: $connectedDb"
        exit 1
    }
} catch {
    Write-Error "POSTGRESQL_AUTH_REQUIRED: Unable to connect to PostgreSQL maintenance database '$MaintenanceDb'. Check credentials."
    exit 1
}

$connectedDbTrimmed = ($connectedDb | Out-String).Trim()
if ($connectedDbTrimmed -ne $MaintenanceDb) {
    Write-Error "CRITICAL SAFETY ABORT: Connected to '$connectedDbTrimmed', expected '$MaintenanceDb'!"
    exit 1
}
Write-Host "[ASSERTION 1 PASSED] Verified connected database is '$MaintenanceDb'."

# Safety Assertion 3: Verify campuslms_dev is present and untouched
$devDbCheck = (psql -U $PgUser -d $MaintenanceDb -w -t -A -c "SELECT 1 FROM pg_database WHERE datname = '$ProtectedDevDb';" 2>&1 | Out-String).Trim()
if ($devDbCheck -ne "1") {
    Write-Warning "Development database '$ProtectedDevDb' not found in cluster. Verification continuing with strict safeguards."
} else {
    Write-Host "[ASSERTION 2 PASSED] Protected development database '$ProtectedDevDb' confirmed present and safe."
}

# Execute requested action
switch ($Action) {
    "verify" {
        $testDbExists = (psql -U $PgUser -d $MaintenanceDb -w -t -A -c "SELECT 1 FROM pg_database WHERE datname = '$TargetTestDb';" 2>&1 | Out-String).Trim()
        if ($testDbExists -eq "1") {
            Write-Host "[STATUS] Test database '$TargetTestDb' is present."
        } else {
            Write-Host "[STATUS] Test database '$TargetTestDb' does not exist yet (clean state)."
        }
    }

    "recreate" {
        Write-Host "Terminating background connections on '$TargetTestDb' only..."
        psql -U $PgUser -d $MaintenanceDb -w -c "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = '$TargetTestDb' AND pid <> pg_backend_pid();" | Out-Null

        Write-Host "Dropping '$TargetTestDb' if exists..."
        psql -U $PgUser -d $MaintenanceDb -w -c "DROP DATABASE IF EXISTS $TargetTestDb;"
        if ($LASTEXITCODE -ne 0) { throw "Failed to drop test database '$TargetTestDb'!" }

        Write-Host "Creating fresh '$TargetTestDb'..."
        psql -U $PgUser -d $MaintenanceDb -w -c "CREATE DATABASE $TargetTestDb;"
        if ($LASTEXITCODE -ne 0) { throw "Failed to create test database '$TargetTestDb'!" }

        Write-Host "[SUCCESS] Fresh isolated test database '$TargetTestDb' ready."
    }

    "teardown" {
        Write-Host "Terminating background connections on '$TargetTestDb' only..."
        psql -U $PgUser -d $MaintenanceDb -w -c "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = '$TargetTestDb' AND pid <> pg_backend_pid();" | Out-Null

        Write-Host "Dropping '$TargetTestDb'..."
        psql -U $PgUser -d $MaintenanceDb -w -c "DROP DATABASE IF EXISTS $TargetTestDb;"
        if ($LASTEXITCODE -ne 0) { throw "Failed to teardown test database '$TargetTestDb'!" }

        Write-Host "[SUCCESS] Test database '$TargetTestDb' torn down cleanly."
    }
}
