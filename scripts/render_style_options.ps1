param(
  [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
)

$ErrorActionPreference = "Stop"

$renderer = Join-Path $Root "scripts\render_html_png.ps1"
$exampleDir = Join-Path $Root "examples\style-options"
$outputDir = Join-Path $exampleDir "outputs"
New-Item -ItemType Directory -Force -Path $outputDir | Out-Null

$pairs = @(
  @("01_white_explainer.html", "01_white_explainer.png"),
  @("02_light_architecture.html", "02_light_architecture.png"),
  @("03_dark_architecture.html", "03_dark_architecture.png"),
  @("04_hybrid_report.html", "04_hybrid_report.png")
)

foreach ($pair in $pairs) {
  $html = Join-Path $exampleDir $pair[0]
  $out = Join-Path $outputDir $pair[1]
  powershell -ExecutionPolicy Bypass -File $renderer -Html $html -Out $out -Width 1920 -Height 1080
}

Write-Host "Rendered style option PNG files under $outputDir"
