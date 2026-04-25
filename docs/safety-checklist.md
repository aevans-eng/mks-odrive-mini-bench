# Safety Checklist — Before ANY Powered Test

> A 150KV D6374 through a 5:1 gearbox can produce 16 Nm. That will break fingers and strip plastic gears without warning.

- [ ] **Brake resistor connected** — aggressive deceleration without one causes bus overvoltage and ODrive faults
- [ ] **Current limits set** — cap `motor.config.current_lim` well below motor max during early tests. Start at 5A, increase incrementally
- [ ] **Watchdog enabled** — `axis.config.watchdog_timeout` (e.g., 0.5s). If your Python script crashes, ODrive disables the axis instead of holding last command
- [ ] **E-stop ready** — know how to kill power instantly. `odrv0.axis0.requested_state = AXIS_STATE_IDLE` is software e-stop; physical power switch is better
- [ ] **Encoder coupling verified** — encoder slip causes "disastrous oscillations or runaway" (ODrive docs). Check coupling is tight before every session
- [ ] **Hands clear of pinch points** — gearbox output can snap to position. Keep clear during position/torque control
- [ ] **Actuator securely mounted** — loaded tests and high-speed tests need proper fixturing. Do not hold by hand.
