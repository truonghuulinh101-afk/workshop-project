# Diagnostic script: check venv and pip status
$venvPath = ".\.venv"

if (-not (Test-Path $venvPath)) {
    Write-Host "Virtual environment not found at $venvPath"
    exit 1
}

# Check activation script
$activateScript = Join-Path $venvPath "Scripts\Activate.ps1"
if (-not (Test-Path $activateScript)) {
    Write-Warning "Activation script not found at $activateScript"
}

# Display interpreter info
Write-Host "Python invoked by 'python':"
& python -c "import sys; print('executable:', sys.executable); print('prefix:', sys.prefix)"

# Show pip existence
Write-Host "pip check (python -m pip):"
try {
    & python -m pip --version
} catch {
    Write-Warning "'python -m pip' failed. Try running 'python -m ensurepip --upgrade' and then 'python -m pip install -r requirements.txt'"
}

# Check pip as a command
Write-Host "pip command check:"
Get-Command pip -ErrorAction SilentlyContinue | ForEach-Object { Write-Host $_.Name $_.Path }

Write-Host "Done. If pip is missing inside the venv, try: 'python -m ensurepip --upgrade' and then 'python -m pip install -r requirements.txt'."