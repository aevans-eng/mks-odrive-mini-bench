# MKS ODrive Mini Bench

Small, Windows-first motor-control toolkit for the `MKS ODrive Mini v1.0` and similar legacy ODrive-compatible boards.

This repo is for bench bring-up, safe first motion, and quick operator control:

- USB driver setup with Zadig
- isolated Python environment for the working `odrive` stack
- probe/status scripts
- self-contained CLI motion commands
- simple Tkinter bench GUI

It is intentionally narrow. It does **not** try to be a full ODrive dashboard.

## What This Repo Solves

The `MKS ODrive Mini` looks like an old `ODrive 3.6` USB device in Windows, but the working PC stack is not the same as a generic modern ODrive setup.

In this repo, the known-good Windows path is:

- `odrive==0.5.1.post0`
- `libusb-package`
- `WinUSB` on the board's **Native Interface**

That combination was enough to:

- connect reliably over USB
- calibrate
- run low-speed velocity commands
- operate through a thin GUI that shells out to the proven CLI

## Scope

Good for:

- first connection
- driver troubleshooting
- encoder sanity checks
- calibration
- short velocity / torque / position commands
- simple bench control through a GUI

Not for:

- firmware flashing workflows
- CAN bring-up
- multi-axis assumptions
- full dyno automation
- giant stateful GUIs

## Repo Layout

```text
mks-odrive-mini-bench/
+-- README.md
+-- requirements.txt
+-- data/
+-- docs/
|   +-- SESSION-CHECKLIST.md
|   +-- STACK.md
|   +-- safety-checklist.md
|   +-- xdrive-mini-bare-motor-setup.md
+-- scripts/
|   +-- mks-python-env.ps1
|   +-- 00-verify-stack.ps1
|   +-- 01-probe-board.ps1
|   +-- 02-open-session-panel.ps1
|   +-- 03-open-zadig.ps1
|   +-- 10-agent-control.ps1
|   +-- 11-safe-smoke-test.ps1
|   +-- odrive_probe.py
|   +-- mks_agent_control.py
|   +-- odrive-session-panel.py
|   +-- xdrive_first_spin.py
```

## Hardware Assumptions

Current assumptions behind the defaults:

- board: `MKS ODrive Mini v1.0`
- motor: `D6374 150KV`
- encoder: incremental encoder path, often `AMT-102`
- brake resistor installed
- current-limited DC supply
- Windows host

If your hardware differs, the scripts still help, but you should not blindly trust the default values.

## Install

### 1. Clone or copy the repo

```powershell
git clone <repo-url>
Set-Location .\mks-odrive-mini-bench
```

If you are starting from a local copy only:

```powershell
Set-Location .\mks-odrive-mini-bench
```

### 2. Create the Python environment

The scripts prefer a local `.venv-odrive051` environment automatically.

```powershell
python -m venv .venv-odrive051
.\.venv-odrive051\Scripts\python.exe -m pip install --upgrade pip
.\.venv-odrive051\Scripts\python.exe -m pip install -r .\requirements.txt
```

If `python` is not on PATH, use `py -3 -m venv .venv-odrive051` or the full path to your Python executable.

### 3. Install the USB driver with Zadig

Open Zadig:

```powershell
PowerShell -ExecutionPolicy Bypass -File .\scripts\03-open-zadig.ps1
```

Download and run Zadig from the page that opens. Then in Zadig:

1. `Options -> List All Devices`
2. Select `ODrive 3.6 Native Interface`
3. Install or replace the driver with `WinUSB`

Do **not** switch the `CDC` interface for this workflow.

### 4. Verify the stack

```powershell
PowerShell -ExecutionPolicy Bypass -File .\scripts\00-verify-stack.ps1
```

Expected:

- Python found
- `odrive` import works
- `bleak` import works
- `matplotlib` import works
- CLI and GUI syntax checks pass

## First Session

### Probe first

```powershell
PowerShell -ExecutionPolicy Bypass -File .\scripts\01-probe-board.ps1
```

This:

- connects over USB
- applies a conservative profile
- prints bus voltage and controller summary
- writes probe output to:
  - `data\motor-controller-probe.json`

### Run a smoke test

```powershell
PowerShell -ExecutionPolicy Bypass -File .\scripts\11-safe-smoke-test.ps1
```

This is the fastest answer to:

- does USB comms work?
- does calibration pass?
- can it do a tiny motion?
- does it return to idle?

## GUI

Launch the thin bench panel:

```powershell
PowerShell -ExecutionPolicy Bypass -File .\scripts\02-open-session-panel.ps1
```

The GUI is intentionally thin:

- status refresh
- calibrate
- idle
- smoke test
- bare vs gearbox presets
- self-contained velocity / torque / position commands
- log window

The GUI does **not** hold a complicated live controller state machine. It shells out to the working CLI one command at a time.

## CLI

### Status

```powershell
PowerShell -ExecutionPolicy Bypass -File .\scripts\10-agent-control.ps1 --profile bare --ratio 1 --current-limit 5 status
```

### Calibrate

```powershell
PowerShell -ExecutionPolicy Bypass -File .\scripts\10-agent-control.ps1 --profile bare --ratio 1 --current-limit 5 calibrate
```

### Tiny velocity move

```powershell
PowerShell -ExecutionPolicy Bypass -File .\scripts\10-agent-control.ps1 --profile bare --ratio 1 --current-limit 5 velocity --rpm 6 --seconds 1 --calibrate
```

### Tiny torque move

```powershell
PowerShell -ExecutionPolicy Bypass -File .\scripts\10-agent-control.ps1 --profile bare --ratio 1 --current-limit 5 torque --nm 0.1 --seconds 1 --calibrate
```

### Small position move

```powershell
PowerShell -ExecutionPolicy Bypass -File .\scripts\10-agent-control.ps1 --profile bare --ratio 1 --current-limit 5 position --deg 45 --timeout-s 8 --calibrate
```

### Idle

```powershell
PowerShell -ExecutionPolicy Bypass -File .\scripts\10-agent-control.ps1 --profile bare --ratio 1 --current-limit 5 idle
```

## Bare vs Gearbox Presets

`bare`

- ratio `1`
- lower current defaults
- smaller first-motion commands
- intended for bare motor bring-up

`gearbox`

- ratio `5`
- output units assume `5:1` gearbox
- better for assembled actuator testing

The ratio matters because the GUI and CLI display output-side units while the controller still runs motor-side units internally.

## Safety Rules

- one USB/native-protocol client at a time
- brake resistor installed
- current-limited supply
- probe first, motion second
- do not jump straight to large torque or speed
- if anything feels wrong, go idle and cut DC power

Read:

- [docs/SESSION-CHECKLIST.md](docs/SESSION-CHECKLIST.md)
- [docs/safety-checklist.md](docs/safety-checklist.md)

## Known MKS Quirks

These matter for this board family:

- `odrive==0.5.4` may enumerate in Windows but fail to complete a reliable native USB handshake
- `odrive==0.5.1.post0` is the working stack here
- `libusb-package` is needed on Windows so PyUSB has a backend
- set control mode before requesting `CLOSED_LOOP_CONTROL`
- do not leave the watchdog enabled during probe/status/calibrate-only flows
- clear stale faults before judging a fresh command result

## Troubleshooting

### `find_any()` hangs or fails

Check:

- board has DC power
- USB cable is data-capable
- correct driver on `ODrive 3.6 Native Interface`
- only one GUI/CLI client is open
- local env is using `odrive==0.5.1.post0`

### Windows sees the board but Python does not

Usually one of:

- wrong Zadig driver target
- using the wrong `odrive` package version
- missing `libusb` backend

### GUI seems simpler than the old control panel

That is intentional. The old pattern was too stateful and unreliable. This repo prefers:

- small GUI
- safe CLI
- one source of truth for command sequencing

## Notes

This repo was extracted from a larger actuator/gearbox project so the motor-control stack could stand on its own and be easier to reuse, debug, and publish.
