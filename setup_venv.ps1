param(
    [string]$venvName = ".venv"
)

# If 'py' exists use it, fall back to 'python'
# Prefer 'py' with -3, fall back to 'python'
$pythonExe = 'python'
$pythonArgs = @()
if (Get-Command py -ErrorAction SilentlyContinue) {
    $pythonExe = 'py'
    $pythonArgs = @('-3')
}

# Create venv using the chosen interpreter
& $pythonExe @($pythonArgs) -m venv $venvName
Write-Host "Created virtual environment: $venvName"

# Activate in PowerShell scope for remainder of session
$activateScript = Join-Path $venvName "Scripts\Activate.ps1"
if (Test-Path $activateScript) {
    Write-Host "Activating virtual environment..."
    & $activateScript
} else {
    Write-Warning "Activation script not found. You can activate manually: .\$venvName\Scripts\Activate.ps1"
}

# Ensure pip is available, then upgrade and install from requirements
& $pythonExe @($pythonArgs) -m ensurepip --upgrade

function Try-RunPip {
    param(
        [string]$pythonExecutable,
        [string[]]$pipArgs
    )
    try {
        & $pythonExecutable -m pip @pipArgs
        return $true
    } catch {
        $err = $_.Exception.Message
        if ($err -match 'SSLError|CERTIFICATE_VERIFY_FAILED') {
            Write-Warning "pip failed because of SSL certificate verification issue: $err"
            return $false
        } else {
            Write-Warning "pip failed: $err"
            return $false
        }
    }
}

# Try secure install first
$pipHealthy = Try-RunPip -pythonExecutable $($pythonExe + ' ' + ($pythonArgs -join ' ')) -pipArgs @('-m','pip','install','--upgrade','pip')
if (-not $pipHealthy) {
    # Ask user permission to retry with insecure --trusted-host if network/certs are problematic
    $retry = Read-Host -Prompt "pip upgrade failed due to SSL. Retry using --trusted-host as a fallback? (y/n)"
    if ($retry -eq 'y' -or $retry -eq 'Y') {
        Write-Host "Retrying pip upgrade with --trusted-host (less secure)."
        & $pythonExe @($pythonArgs) -m pip install --upgrade pip --trusted-host pypi.org --trusted-host files.pythonhosted.org
    } else {
        Write-Warning "Skipping pip upgrade; you can resolve SSL issue and retry manually."
    }
}

# Install requirements using safer call; if fails with SSL, prompt to retry with --trusted-host
$installSuccess = Try-RunPip -pythonExecutable $($pythonExe + ' ' + ($pythonArgs -join ' ')) -pipArgs @('-m','pip','install','-r','requirements.txt')
if (-not $installSuccess) {
    $retry2 = Read-Host -Prompt "Dependencies installation failed due to SSL. Retry using --trusted-host? (y/n)"
    if ($retry2 -eq 'y' -or $retry2 -eq 'Y') {
        Write-Host "Retrying dependency install with --trusted-host."
        & $pythonExe @($pythonArgs) -m pip install -r requirements.txt --trusted-host pypi.org --trusted-host files.pythonhosted.org
    } else {
        Write-Warning "Skipping dependency install; please resolve SSL issue and run install manually."
    }
}

Write-Host "Done. To open a new PowerShell with the venv activated, run:`n.\$venvName\Scripts\Activate.ps1"}
