param(
  [Parameter(Mandatory=$true)][string]$Html,
  [Parameter(Mandatory=$true)][string]$Out,
  [int]$Width = 1920,
  [int]$Height = 1080
)

$ErrorActionPreference = "Stop"

$htmlPath = (Resolve-Path -LiteralPath $Html).Path
$outPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Out)
$outDir = Split-Path -Parent $outPath
if (-not (Test-Path -LiteralPath $outDir)) {
  New-Item -ItemType Directory -Force -Path $outDir | Out-Null
}

$browsers = @(
  "C:\Program Files\Google\Chrome\Application\chrome.exe",
  "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
  "C:\Program Files\Microsoft\Edge\Application\msedge.exe"
)

$browser = $browsers | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $browser) {
  throw "No Chrome/Edge executable found for headless screenshot."
}

if (Test-Path -LiteralPath $outPath) {
  Remove-Item -LiteralPath $outPath -Force
}

$profile = Join-Path ([System.IO.Path]::GetTempPath()) ("one-page-explainer-browser-profile-" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force -Path $profile | Out-Null

$fileUrl = "file:///" + ($htmlPath -replace "\\", "/")
$previousErrorActionPreference = $ErrorActionPreference
$ErrorActionPreference = "Continue"
try {
  & $browser `
    --headless=new `
    --no-sandbox `
    --disable-gpu `
    --hide-scrollbars `
    --allow-file-access-from-files `
    --user-data-dir="$profile" `
    --window-size="$Width,$Height" `
    --screenshot="$outPath" `
    "$fileUrl" 2>&1 | Out-Null
  $browserExitCode = $LASTEXITCODE
}
finally {
  $ErrorActionPreference = $previousErrorActionPreference
  if (Test-Path -LiteralPath $profile) {
    Remove-Item -LiteralPath $profile -Recurse -Force -ErrorAction SilentlyContinue
  }
}

Start-Sleep -Milliseconds 500
if (-not (Test-Path -LiteralPath $outPath)) {
  throw "Screenshot was not created: $outPath (browser exit code: $browserExitCode)"
}

$item = Get-Item -LiteralPath $outPath
if ($item.Length -le 0) {
  throw "Screenshot is empty: $outPath (browser exit code: $browserExitCode)"
}

$item | Select-Object FullName,Length,LastWriteTime
