param(
  [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
  [string]$Target = (Join-Path $env:USERPROFILE ".codex\skills\one-page-explainer-infographic")
)

$ErrorActionPreference = "Stop"

New-Item -ItemType Directory -Force -Path $Target | Out-Null

$items = @(
  "SKILL.md",
  "README.md",
  "scripts",
  "resources",
  "references",
  "examples",
  "tests"
)

foreach ($item in $items) {
  $source = Join-Path $Root $item
  if (Test-Path -LiteralPath $source) {
    Copy-Item -LiteralPath $source -Destination $Target -Recurse -Force
  }
}

Write-Host "Installed one-page-explainer-infographic to $Target"
