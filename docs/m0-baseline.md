# M0 — Extracted simulation baseline

## Configuration

- Jolt Physics, original penetration and speculative-contact settings
- Cylinder: radius 35 mm, height 220 mm, mass 50 g
- Two hinged fingers: each 30 x 120 x 40 mm, mass 20 g
- Approach torque: 0.0001 N m
- Hold torque: 0.01 N m
- Torque ramp duration: 2 seconds
- Gravity disabled on all three dynamic bodies

## Smoke test

Godot 4.8, headless, fixed 60 FPS, 360 frames; exit code 0. Both fingers passed their contact impulse threshold at reported physics frame 52. The controller visited APPROACH, CONTACT_ACQUISITION, FORCE_BUILDUP and HOLD. During HOLD, the reported force estimate for each finger was about 0.0895 N. These are simulator observations, not calibrated physical measurements.

## Limitations to investigate

- Jolt reports both hinge limit bias values as unsupported and ignores them. M0 preserves the original scene parameters.
- The contact-force calculation and reference frames have not been independently validated.
- A zero-gravity hold does not establish frictional stability under load, lifting ability, repeatability or physical grasp success.
- Only a headless smoke test has been performed; desktop rendering and mobile performance remain unverified.

M1 should add a documented mechanics model, consistent telemetry with units, plots and a repeatable visual experiment.
