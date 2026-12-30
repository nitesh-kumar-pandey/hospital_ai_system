# Start FastAPI backend and Streamlit frontend in separate PowerShell windows
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$venvActivate = Join-Path $root "venv\Scripts\Activate.ps1"

if (Test-Path $venvActivate) {
    $activateCmd = "& `"$venvActivate`"; "
} else {
    $activateCmd = ""
}

Write-Host "Starting FastAPI backend on http://localhost:8000 ..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList "-NoExit", "-Command", "Set-Location `"$root`"; $activateCmd uvicorn app.main:app --reload --port 8000"

Start-Sleep -Seconds 2

Write-Host "Starting Streamlit frontend on http://localhost:8501 ..." -ForegroundColor Green
Start-Process powershell -ArgumentList "-NoExit", "-Command", "Set-Location `"$root`"; $activateCmd streamlit run frontend/streamlit_app.py"
