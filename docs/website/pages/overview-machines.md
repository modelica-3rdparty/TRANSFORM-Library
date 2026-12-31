---
title: Choosing a pump or a turbine
class: TRANSFORM.Fluid.Machines
kind: package
group: Machines
summary: This group holds pumps for liquids and turbines for steam and gas. The models differ in the data they need and in the flows for which they hold.
---
## Choosing

**Start with `Pump_FourQuadrant`** for a pump: it runs with a rated point alone. For a trip add the inertia and the torque of the motor. For steam start with `SteamTurbine` and its nominal pressures, flow and temperature.

| Case | Take | Reason |
| --- | --- | --- |
| New pump model; trip, coast-down, reverse flow | [`Pump_FourQuadrant`](../Fluid/Machines/Pump_FourQuadrant.html) | Any speed and flow; without your curve, the map of a similar pump |
| Normal running, head from the flow | [`Pump`](../Fluid/Machines/Pump.html) | Curves of the data sheet; `Pump_wShaft` with a shaft |
| Normal running, flow from the head | [`Pump_Controlled`](../Fluid/Machines/Pump_Controlled.html) | Acts like a resistance between two pressures |
| Only the flow matters | [`Pump_SimpleMassFlow`](../Fluid/Machines/Pump_Controlled.html) | No curve, no power |
| Only the outlet pressure or the pressure rise matters | [`Pump_PressureBooster`](../Fluid/Machines/Pump_Controlled.html) | No curve, no power |
| Your own four-quadrant tables, homologous | [`TurboPump_homologouscurves`](../Fluid/Machines/TurboPump_homologouscurves.html) | Reads the tables as published |
| Steam turbine without extraction | [`SteamTurbine`](../Fluid/Machines/SteamTurbine.html) | One group of stages |
| Steam turbine with extraction | [`MultiStageTurbine`](../Fluid/Machines/SteamTurbine.html) | Stages on one shaft with a port at each tap |
| Turbine for a gas | [`Turbine_SinglePhase_Stodola`](../Fluid/Machines/Turbine_SinglePhase_Stodola.html) | Any medium that does not condense |

### What fits together

- **Pump and circuit:** a pump without its own volume (`V = 0`, the default) stands between parts that give a pressure. With a volume it gives a pressure itself, at `port_b` of `Pump_FourQuadrant` and at `port_a` of `Pump`; put a resistance or a pipe at that port. `Pump_PressureBooster` always gives the pressure at `port_b`, with `use_dp = true` as the inlet pressure plus a rise.
- **Pump and drive:** a set point with `controlType`, as a signal with `use_port = true`, or a shaft. `Pump_FourQuadrant` uses the shaft unless `use_shaft = false`. A [motor](../Mechanics/SimpleMotor.html) or an inertia connects to it.
- **Turbine and steam:** a [`ValveCompressible`](../Fluid/Valves/ValveIncompressible.html) and a volume at the inlet, and an [`IdealCondenser`](../Fluid/Volumes/IdealCondenser.html) or another volume at the outlet. `SteamTurbine` needs a component `system` of `Modelica.Fluid.System`.
- **Turbine and shaft:** a [generator](../Electrical/PowerConverters/Generator.html) on a grid, or an inertia, because the turbine does not set the speed.
- **Curves** for `Pump` and `Pump_wShaft` are [pump characteristics](../Fluid/ClosureRelations/PumpCharacteristics/Models/Head/PerformanceCurve.html). `Pump_Controlled` has its own set.

### Not in this group

There is no compressor or fan with a map. Where the circuit is cut open, a [mass flow source](../Fluid/BoundaryConditions/MassFlowSource_T.html) can stand for the pump. Speed for a wanted flow: [feed forward](../Controls/FeedForward/getRPM_centrifugalPump.html).
