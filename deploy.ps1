
$deployPath = "C:\CI-CD\deployment"
$jarPath = "$deployPath\hello-cicd-0.0.1-SNAPSHOT.jar"
$pidFile = "$deployPath\app.pid"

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

# Start new application
$app = Start-Process -FilePath "java" `
    -ArgumentList "-jar", "`"$jarPath`"" `
    -WorkingDirectory $deployPath `
    -RedirectStandardOutput "$deployPath\app.log" `
    -RedirectStandardError "$deployPath\app-error.log" `
    -PassThru

$app.Id | Set-Content $pidFile

Write-Host "Application started. PID: $($app.Id)"
