# Robotic Grasping Lab

An independent experimental platform for robotic grasping, contact mechanics, sensing and control. The goal is to progress from repeatable simulation experiments to physical sensing and control and, eventually, adaptive grasping.

## Current experiment (M0)

A cylindrical test object and two opposed, hinged rigid-body fingers in Godot. A discrete controller commands closing torque in four states:

`APPROACH -> CONTACT_ACQUISITION -> FORCE_BUILDUP -> HOLD`

The fingers apply angular damping and estimate contact force from the physics engine's contact impulses. The console reports torque, estimated normal force, angle, angular velocity and object motion. This is a torque-command baseline, not closed-loop force control.

### Run

Godot 4.8 was used for the smoke test (the extracted project retains its original 4.7 project features and Jolt physics settings).

Open `project.godot` in the Godot editor and press F5. On systems with Vulkan renderer issues, the compatibility renderer can be selected at launch:

```sh
godot --path . --rendering-method gl_compatibility
```

For a headless smoke test from the repository root:

```sh
godot --headless --editor --import --path . --quit
godot --headless --path . --fixed-fps 60 --quit-after 360
```

Expected console sequence: bilateral contact, force buildup, and HOLD. See [M0 observations](docs/m0-baseline.md) for the initial test and limitations.

## Roadmap

| Milestone | Objective |
| --- | --- |
| M0 | Extract the existing lab into a standalone Godot project |
| M1 | Reproducible, documented grasp experiment with mechanics, telemetry, charts and visual demonstration |
| M2 | Closed-loop force control |
| M3 | Friction, slip detection and stable grasp experiments |
| M4 | Physical finger prototype, sensing and embedded control |
| M5 | Simulation-to-real comparison |
| M6 | Adaptive grasping using machine learning |

Planned tools: Godot for simulation, Blender for geometry, mathematical mechanics and control models, STM32 with Rust firmware for hardware, Python for measurement analysis and ML, and KiCad/SPICE where circuit design is needed.

This repository contains laboratory experiments only. It does not depend on any game scenes or assets.
