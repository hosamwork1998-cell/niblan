$ErrorActionPreference = 'Stop'

Write-Host 'Starting NIBLAN stack...' -ForegroundColor Cyan

try {
  docker version | Out-Null
}
catch {
  Write-Host 'Docker Desktop is not running or Docker is not available.' -ForegroundColor Red
  Write-Host 'Please start Docker Desktop and run this script again.' -ForegroundColor Yellow
  exit 1
}

docker compose up --build -d

Write-Host 'NIBLAN stack started.' -ForegroundColor Green
Write-Host 'Open http://localhost:3000 for the web app' -ForegroundColor Green
Write-Host 'Open http://localhost:5173 for Creator Studio' -ForegroundColor Green
