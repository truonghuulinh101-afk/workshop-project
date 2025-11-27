# Verify the virtual environment by importing pandas and printing the version
$pythonCmd = "python"
try {
    & $pythonCmd -c "import pandas as pd; print('pandas version:', pd.__version__)"
} catch {
    Write-Error "Failed to run test. Are you sure the virtual environment is activated and pandas is installed?"
}
