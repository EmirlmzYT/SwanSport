@echo off
setlocal
cd /d "%~dp0.."
where node >nul 2>nul
if errorlevel 1 (
  echo Node.js 20 veya ustu gerekiyor.
  pause
  exit /b 1
)
if not exist "tools\unified-test-center\node_modules\playwright" (
  call npm ci --prefix tools\unified-test-center --no-audit --no-fund
  if errorlevel 1 exit /b 1
)
node tools\unified-test-center\launch.mjs
if errorlevel 1 (
  echo QA merkezi baslatilamadi.
  pause
)
