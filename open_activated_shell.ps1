param(
    [string]$venvName = '.venv'
)

$activatePath = Join-Path $venvName 'Scripts\Activate.ps1'
if (-not (Test-Path $activatePath)) {
    Write-Error "Activation script not found: $activatePath"
    exit 1
}

# Start a new PowerShell window with the venv activated
Start-Process powershell -ArgumentList "-NoExit", "-Command", ". $activatePath"

Write-Host "A new PowerShell window has been opened with virtual environment activated."