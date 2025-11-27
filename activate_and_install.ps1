param(
    [string]$venvName = ".venv"
)

# Determine python executable to run (prefer py -3)
$pythonExe = 'python'
$pythonArgs = @()
if (Get-Command py -ErrorAction SilentlyContinue) {
    $pythonExe = 'py'
    $pythonArgs = @('-3')
}

# Helper to run the venv python directly
function Get-VenvPythonPath {
    param([string]$Venv)
    $winPy = Join-Path $Venv 'Scripts\python.exe'
    if (Test-Path $winPy) { return $winPy }
    return $null
}

# Ensure venv exists (create if missing)
if (-not (Test-Path $venvName)) {
    Write-Host "Creating virtual environment: $venvName"
    & $pythonExe @($pythonArgs) -m venv $venvName
}

# Get venv python path
$venvPython = Get-VenvPythonPath -Venv $venvName
if (-not $venvPython) {
    Write-Error "Could not find venv python executable at $venvName\Scripts\python.exe"
    exit 1
}

# Install using the venv's python directly; no activation needed
& $venvPython -m ensurepip --upgrade
& $venvPython -m pip install --upgrade pip
& $venvPython -m pip install -r requirements.txt

Write-Host "Dependencies installed using: $venvPython"
Write-Host "To activate this venv for interactive use, run:`n.\$venvName\Scripts\Activate.ps1"