---
title: Solid volumes and walls with one temperature
class: TRANSFORM.HeatAndMassTransfer.Volumes.SimpleWall
kind: component
summary: These models give a whole wall or a piece of a solid one temperature. They store heat, and the walls also have the resistance to heat that passes through them. Two of the volumes also hold trace substances.
limit: One temperature is too coarse for a thick wall with strong cooling. At a Biot number of 0.5, a wall cooled on both sides takes 29 % too long to give off half of its heat. Use `Conduction_1D` there.
scope:
  code: Heat stored and passed, sources, substances
  calculation: Substances in a slab of 20 volumes
  validation: No measurement compared yet
none:
  validation: No measurement has been compared yet. The error of the single temperature follows from an exact solution and is shown in the figure under [Whether one temperature is enough](#whether-one-temperature-is-enough).
checks:
- kind: code
  what: "Temperatures and heat flows of walls between two temperatures, with a heat source, with each choice of the exposed states, and with a heat capacity that varies, `SimpleWall_noMedia`"
  reference: Exponential solutions and energy balance, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.LumpedWall_GivenProperties
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]"]
  page: lumped-solids
- kind: code
  what: "Steady heat flow from a face at 450 to 750 K through the insulation of a pipe and flat insulation to air at 290 K, and through a plate to a face at 290 K; outer temperature of the pipe insulation, and temperature of an insulation that cools. Conductivity linear in the temperature, one port at the wall temperature, all three walls"
  reference: Integral of the conductivity over the temperature, and the balance of the cooling wall, calculated outside Modelica
  test: TRANSFORMTest.HeatAndMassTransfer.LumpedWall_ExposedState
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]"]
  page: lumped-solids
- kind: code
  what: "Temperatures and heat flows of walls that heat up from 700 to 1400 K and from 850 to 1556 K, `SimpleWall_noMedia` with its default properties and `SimpleWall` with the same"
  reference: Energy balance, integrated outside Modelica
  test: TRANSFORMTest.HeatAndMassTransfer.LumpedWall_HotDefault
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  page: lumped-solids
- kind: code
  what: "Temperatures with a heat capacity that depends on temperature or time, `SimpleWall_noMedia` and `UnitVolume`"
  reference: Integral of the heat capacity, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.LumpedSolids_VariableHeatCapacity
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: lumped-solids
- kind: code
  what: "Temperature of insulated steel walls from 900 K with 1 kW/kg for 200 s, `SimpleWall` and `SimpleWall_Cylinder`"
  reference: Energy balance, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.FixedMass_GivenPower
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: wall-heat-storage
- kind: code
  what: "Temperature of insulated solids that change their size while they are heated, `UnitVolume`, `UnitVolume_withMedia`, `SimpleWall_Cylinder` and `SimpleWall_noMedia`"
  reference: Energy balance with a fixed mass, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.FixedMass_ChangingSize
  vars: ["unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]"]
  page: wall-heat-storage
- kind: code
  what: "Concentration of two substances, one lost and one released inside, four parallel volumes, `UnitVolume_wTraceMass`"
  reference: Mole balance, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.LumpedWall_GivenProperties
  vars: ["unitTests.x[8]", "unitTests.x[9]"]
  page: lumped-solids
- kind: code
  what: "Concentration with a constant source, `UnitVolume_wTraceMass` and `UnitVolume_wTraceMass_withMedia`"
  reference: Mole balance, by hand
  test: TRANSFORMTest.Fluid.TraceSubstances.Trace_FreeStart
  vars: ["unitTests.x[6]", "unitTests.x[7]"]
  page: trace-substances
- kind: calculation
  what: "Mean concentration of two substances that enter or leave a slab through one face, 20 volumes `UnitVolume_wTraceMass`, from 100 s on"
  reference: Exact solution (series)
  note: With 5 volumes the error is up to 5 % at 100 s and 0.8 % at 1000 s.
  test: TRANSFORMTest.HeatAndMassTransfer.Resistances.MassPlane_Slab
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: lumped-solids
not_covered: |
  - The error of one temperature in a real transient.
---
## Choosing

| Case | Class |
| --- | --- |
| Plane wall between two heat ports | `SimpleWall` |
| Round wall, or a solid rod | `SimpleWall_Cylinder` |
| Plane wall whose density, heat capacity and conductivity you give | `SimpleWall_noMedia` |
| Piece of solid with one port and no resistance | `UnitVolume_withMedia`, or `UnitVolume` with your own properties |
| The same with trace substances | `UnitVolume_wTraceMass_withMedia`, or `UnitVolume_wTraceMass` with your own properties |

For temperatures inside the wall use [heat conduction in a solid](../DiscretizedModels/Conduction_1D.html).

## Equations

The solid has the mass $m$, the specific internal energy $u$ and one temperature $T$:

$$m \frac{du}{dt} = \sum \frac{Q_{port}}{N} + Q_{gen}$$

$N$ is `nParallel` in the `UnitVolume` classes and 1 in the walls. The mass is the size at the start times the density at the reference temperature of the material. In the classes with given properties it is the size times `d` at the start, and $m\, c_p\, dT/dt$ stands on the left. A wall splits its resistance $R$ between its two ports:

$$Q_a = \frac{T_a - T}{R/2}, \qquad Q_b = \frac{T_b - T}{R/2}$$

| Wall | Resistance |
| --- | --- |
| Plane, thickness `th`, area $A$ | $R = \dfrac{th}{\lambda A}$ |
| Round, length $L$, radii $r_i$ and $r_o$ | $R = \dfrac{\ln(r_o/r_i)}{2 \pi \lambda L}$ |
| Solid rod | $R = \dfrac{1}{4 \pi \lambda L}$ |

The conductivity $\lambda$ is that at the mean temperature of the wall: at $T$, or at the mean of the two ports if one of them has the wall temperature. The steady heat flow through a wall is then exact if the conductivity changes linearly over all temperatures between its faces.

Leave one port of a solid rod open and cool the other one. In the steady state, with uniform heating and constant conductivity, $T$ is then the exact average of the rod.

The amount $n$ of a trace substance in a volume follows from $dn/dt = J_{port}/N + J_{gen}$, with $n = C\, V$ and the concentration $C$ in mol for each m³ of the solid.

## Assumptions and limits

- **One temperature.** The heat stored in a wall while heat passes through it is not exact. The figure below shows the error.
- **Fixed mass.** A size that changes during the run stretches the material and does not add any.
- **Sizes.** A negative volume, for example with an outer radius below the inner one, stops the run with a message.
- **Heat made in a plane wall.** With both faces cooled, the rise of $T$ above the faces is 3 times the exact average rise and 2 times the exact peak. A smaller `R` corrects this, see below.
- **No resistance in a `UnitVolume`.** Its port is at the temperature and the concentration of the volume. Connect a resistance from `Resistances.Heat` or `Resistances.Mass`.
- **No decay** of trace substances. Give it as a negative `nC_gen`.

## Use

### Whether one temperature is enough

{{figure lumped-wall | Steel plate at 400 K, cooled on both sides by a fluid at 300 K. Conductivity 20 W/(m K), density 8000 kg/m³, heat capacity 500 J/(kg K).}}

The Biot number is the heat transfer coefficient times half the thickness over the conductivity. Below 0.1 the time to lose half of the heat is at most 7 % too long.

### Resistance and exposed states

- By default both ports have half of `R`. This suits heat that passes from one side to the other.
- For a plane wall that is cooled or heated alike on both sides, also with uniform heat made inside, a third of the resistance fits better: $R = th/(3 \lambda A)$. $T$ is then the average of the exact profile in the steady state, and close to it in a slow transient. Do not use it when heat passes from one side to the other or only one side is cooled.
- `exposeState_a = true` puts the port at the temperature of the wall and all of `R` on the other side. With both true, `R` has no effect.

### Values to set

- `UnitVolume_withMedia` and `UnitVolume_wTraceMass_withMedia` have no usable default for `Material`. `SimpleWall` and `SimpleWall_Cylinder` take stainless steel 304.
- `SimpleWall_noMedia` has defaults for density, heat capacity and conductivity whose material and source are not known; they resemble carbon steel. Give all three for your material: a forgotten one keeps its default without a message.
- If you write `lambda` of `SimpleWall_noMedia` as an expression of the temperature and expose one port, use the mean of the two port temperatures. `T` is then the temperature of that port, not of the middle.
- In the classes with given properties the variable `U` is the stored energy only if `cp` is constant.
- `T_start` is 25 °C by default. `energyDynamics = FixedInitial` holds it at the start.
- `traceDynamics` has its own default, `DynamicFreeInitial`, and does not follow `energyDynamics`.
- In the `UnitVolume` classes `nParallel` counts equal volumes. The ports carry the flows of all of them, but `V`, `Q_gen` and `nC_gen` are those of **one**. In `Conduction_1D` the heat source is that of all together.

## Example

A steel plate of 10 mm at 400 K is cooled on both sides with 500 W/(m² K) at 300 K. The Biot number is 0.125. Copy the model into a new file and run it.

{{code solid-volumes.mo}}

After 45 s the plate is at 336.8 K. By hand, the time constant is $\rho c_p \frac{th}{2} \left(\frac{1}{\alpha} + \frac{th}{2 \lambda}\right)$ = 45 s, so 1/e of 100 K is left. The exact average is 334.0 K. With `R = 0.010/(3*20*area)` added to `plate` the model gives 334.0 K too.
