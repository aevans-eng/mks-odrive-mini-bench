$ErrorActionPreference = "Stop"

$repoRoot = Split-Path $PSScriptRoot -Parent
$venvPython = Join-Path $repoRoot ".venv-odrive051\Scripts\python.exe"

if (Test-Path -LiteralPath $venvPython) {
    $script:MksPython = $venvPython

    $libusbDir = Join-Path $repoRoot ".venv-odrive051\Lib\site-packages\libusb_package"
    if (Test-Path -LiteralPath $libusbDir) {
        $env:PATH = "$libusbDir;$env:PATH"
    }
}
elseif ($env:PYTHON -and (Test-Path -LiteralPath $env:PYTHON)) {
    $script:MksPython = $env:PYTHON
}
else {
    $pythonCmd = Get-Command python -ErrorAction SilentlyContinue
    if ($pythonCmd) {
        $script:MksPython = $pythonCmd.Source
    }
    else {
        $pyCmd = Get-Command py -ErrorAction SilentlyContinue
        if ($pyCmd) {
            $script:MksPython = $pyCmd.Source
        }
        else {
            throw "Python not found. Create .venv-odrive051 or set PYTHON to a Python executable."
        }
    }
}
