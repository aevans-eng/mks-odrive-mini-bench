$ErrorActionPreference = "Stop"

$root = $PSScriptRoot
$repoRoot = Split-Path $root -Parent
. (Join-Path $root "mks-python-env.ps1")
$python = $script:MksPython
$jsonOut = Join-Path $repoRoot "data\motor-controller-probe.json"

if (-not (Test-Path -LiteralPath $python)) {
    throw "Python not found at $python"
}

New-Item -ItemType Directory -Force -Path (Split-Path $jsonOut -Parent) | Out-Null

& $python `
    (Join-Path $root "odrive_probe.py") `
    --profile bare `
    --current-limit 10.0 `
    --watchdog-timeout 0.5 `
    --json-out $jsonOut
