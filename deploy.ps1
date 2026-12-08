
$deployPath = "C:\CI-CD\deployment"
$jarPath = "$deployPath\hello-cicd-0.0.1-SNAPSHOT.jar"
$pidFile = "$deployPath\app.pid"

# Ensure deployment directory exists
if (!(Test-Path $deployPath)) {
    New-Item -ItemType Directory -Path $deployPath -Force | Out-Null
}

# Stop old application safely
if (Test-Path $pidFile) {

    $oldPid = [int](Get-Content $pidFile)

    $oldProcess = Get-CimInstance Win32_Process `
        -Filter "ProcessId = $oldPid" `
        -ErrorAction SilentlyContinue

    if ($oldProcess -and $oldProcess.CommandLine -like "*$jarPath*") {
        Stop-Process -Id $oldPid -Force
        Write-Host "Old application stopped."
    }
    else {
        Write-Host "Old application not found. Skipping stop."
    }
}

# Prevent Jenkins from killing the application process
$env:JENKINS_NODE_COOKIE = "dontKillMe"

# Start new Spring Boot application
$app = Start-Process -FilePath "java" `
    -ArgumentList "-jar", "`"$jarPath`"" `
    -WorkingDirectory $deployPath `
    -RedirectStandardOutput "$deployPath\app.log" `
    -RedirectStandardError "$deployPath\app-error.log" `
    -PassThru

# Save application PID
$app.Id | Set-Content $pidFile

Write-Host "Application started. PID: $($app.Id)"
