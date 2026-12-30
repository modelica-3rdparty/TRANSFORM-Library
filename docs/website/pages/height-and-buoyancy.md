---
title: Height and buoyancy without a pipe
class: TRANSFORM.Fluid.FittingsAndResistances.ElevationChange
kind: component
summary: One model gives the pressure difference of a fluid column between two heights. Two others give the flow through a passage with the denser fluid on top, driven by the density difference between its ends, with a given or a calculated friction factor.
limit: "In the two buoyancy models the pressure difference between the ports does not drive the flow, and a flow goes on against it. Give the flow a way back outside the passage in your model."
scope:
  code: Columns of oil and water, passages with helium and water
  validation: No measurement compared yet
not_applicable:
  calculation: The models evaluate formulas. Nothing is divided in space or time.
none:
  validation: No measured flow has been compared yet. For natural circulation in a circuit, use pipes with volumes; their pages list the comparisons with measurements.
checks:
- kind: code
  what: "Pressure difference of an oil column of 2 m while gravity doubles (`ElevationChange`)"
  reference: Density times gravity times height, by hand
  test: TRANSFORMTest.Fluid.Gravity.Gravity_FittingsAndVolumes
  vars: ["unitTests.x[1]"]
  scale: 100
  unit: "%"
  page: gravity
- kind: code
  what: "Flow of helium up a passage of 2 m between 600 and 500 °C while gravity doubles, given friction factor"
  reference: Balance of buoyancy and friction, by hand, with the density of the moving gas from the model
  test: TRANSFORMTest.Fluid.Gravity.Gravity_FittingsAndVolumes
  vars: ["unitTests.x[3]"]
  scale: 100
  unit: "%"
  page: gravity
- kind: code
  what: "The same with a calculated friction factor: friction against buoyancy"
  reference: Balance of buoyancy and friction, with the friction factor and the density of the moving gas from the model
  test: TRANSFORMTest.Fluid.Gravity.Gravity_FittingsAndVolumes
  vars: ["unitTests.x[4]"]
  scale: 100
  unit: "%"
  page: gravity
- kind: code
  what: "Flow of water through a passage of 50 mm and 1 m between 325 K and 300 to 350 K, friction calculated in one passage and given in the other, no flow with the lighter water on top"
  reference: "The same balance by hand, with the friction factor of Swamee and Jain or the given one [Swamee1976]"
  test: TRANSFORMTest.Fluid.FittingsAndResistances.Buoyancy_Reversal
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: fitting-losses
- kind: code
  what: "Pressure difference of a column that falls by 6 m, water of 350 K down and 300 K up (`ElevationChange`)"
  reference: "Weight of the arriving water with the density of IAPWS-IF97, by hand"
  test: TRANSFORMTest.Fluid.FittingsAndResistances.StaticHead_Reversal
  vars: ["unitTests.x[3]"]
  page: fitting-losses
- kind: code
  what: "Flow through three resistances, each in series with an `ElevationChange` of 5 m, water of 300 K below water of 350 K, through zero and back"
  reference: "Weight of the arriving water and the law of each resistance, by hand; no flow between the two static heads"
  test: TRANSFORMTest.Fluid.FittingsAndResistances.StaticHead_ZeroFlow
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  unit: kg/s
  page: fitting-losses
- kind: code
  what: "Flow through two columns of 3 m that join a tank directly to a heated volume, forward and backward, at the start"
  reference: "Weight of the water of the tank, the line of the valve behind the volume and its steady heat balance, by hand with IAPWS-IF97"
  test: TRANSFORMTest.Fluid.FittingsAndResistances.ElevationChange_BetweenVolumes
  vars: ["unitTests.x[1]", "unitTests.x[3]"]
  unit: kg/s
  page: fitting-losses
not_covered: |
  - Measurements of a buoyancy-driven flow.
  - Buoyancy models with different pressures at their two ends, and laminar flow in the one that calculates its friction factor.
references:
- {key: Swamee1976, text: "P. K. Swamee, A. K. Jain. *Explicit equations for pipe-flow problems.* Journal of the Hydraulics Division, ASCE 102(5), 657-664, 1976."}
---
## Choosing

| Case | Class |
| --- | --- |
| Two components at different heights, joined without a pipe | `ElevationChange` |
| Flow between a warm lower and a cold upper space, friction factor known | `Buoyancy_specifyFriction` |
| The same, friction factor of a round pipe from the Reynolds number | `Buoyancy_withFriction` |
| Natural circulation in a circuit | Pipes with volumes, such as the [pipe](../Pipes/GenericPipe_MultiTransferSurface.html). They include the weight of the fluid in each part. |

## Equations

**Column.** $\Delta z$ is the height of `port_b` above `port_a` (`dheight`), $\rho$ the density of the fluid at `port_a` (with `use_arrivingFluid = true`, of the fluid that flows in) and $g_n$ gravity:

$$p_a - p_b = \rho\, g_n\, \Delta z$$

**Buoyancy.** With the denser fluid on top, the density difference between the two ends drives, and friction and the loss coefficient $K$ resist:

$$\left(f\, \frac{L}{D} + K\right) \frac{\rho\, v^2}{2} = \max\left(g_n\, \Delta z\, (\rho_b - \rho_a),\, 0\right), \qquad \Delta z = L \sin(\mathtt{angle})$$

$v$ is the velocity from `port_a` to `port_b`, $L$ the length (`length`) and $D$ the diameter (`dimension`). $\rho_a$ and $\rho_b$ are the densities of the fluid that waits at the two ports, and $\rho$ is that of the fluid that moves, which comes from `port_a`. The mass flow is $\rho v \pi D^2/4$. With the viscosity $\mu$, $Re = 4 |\dot m|/(\pi D \mu)$. The friction factor $f$ is given, or it is $64/Re$ below `Re_lam`, the equation of [Swamee1976] above `Re_turb`, and a smooth change between them.

## Assumptions and limits

- **The pressure difference does not drive.** The pressures at the ports count only for density and viscosity in the buoyancy models. A closed space that receives the flow fills up without resistance.
- **One flow in one direction.** An open shaft between two closed rooms has warm fluid going up and cold fluid coming down at the same time. The models give one net flow. The way back must be another path in your model.
- **Lighter fluid on top.** Such a layering is at rest, and the buoyancy models give no flow.
- **Two buoyancy models in one loop.** Each sets a flow of its own, from the full density difference and its own losses alone. The two flows contradict each other, or both are too large. Use one model, and give it the losses of the whole loop.
- **Column without friction.** `ElevationChange` has no resistance. It does not set the flow, so another component of the same path must.
- **One density.** The whole passage of a buoyancy model has the density of the fluid that flows in. The column of an `ElevationChange` has that of the fluid at `port_a`, also in reversed flow, unless you set `use_arrivingFluid = true`.

## Use

{{figure shaft-flow | Air at 1 bar rises through a shaft of 300 mm between two rooms. The way back is not drawn. The figure uses the equation of Buoyancy_specifyFriction with a friction factor of 0.025.}}

- **Direction.** The flow always goes from `port_a` to `port_b`. For warm fluid that rises, put `port_a` at the lower end; for cold fluid that sinks, at the upper end with a negative `angle`.
- **Angle.** `angle` is measured from the horizontal and positive when `port_b` is above `port_a`; a vertical passage has $\pi/2$. The default 0 gives no flow at all.
- **Pressures.** Join both ends of a buoyancy model to components that set the pressure, such as volumes. The model does not set one.
- **Sizes.** The defaults of `length` and `dimension` are 1 m. Set both. `f` and `K` must not both be 0.
- **Given density.** `d` of `ElevationChange` can be replaced by a value of your own, for example the mean of the two ends.
- **Ports of** `ElevationChange`. Put `port_a` where the fluid normally comes from.
- **Reversed flow in** `ElevationChange`. If the flow reverses between two different fluids, set `use_arrivingFluid = true`. This needs a component with flow resistance directly beside it, such as a `NominalLoss` or a valve. Between two volumes, or a volume and a pressure boundary, the start calculation fails. With the switch, below `m_flow_smooth` the density goes over from one fluid to the other. The default of 0.001 kg/s suits pipes of some centimeters. For others, set 0.5 % of the nominal flow. If the value is too large, a normal flow gets a mixed density. If it is too small in a wide pipe, the run can stop where the flow reverses with the lighter fluid on top.
- **Gravity** comes from `systemTF`, unless you set `g_n` in the component.

## Example

Warm air of 40 °C rises through a vertical shaft of 300 mm and 3 m into a space at 20 °C. Beside it, water is pumped into a tank that is 8 m higher.

{{code height-and-buoyancy.mo}}

The air flows with 0.119 kg/s and 1.52 m/s. The water column takes 78 315 Pa.

## Implementation

- **Small density differences.** The flow grows with the root of the density difference, so it changes fast near zero. In `Buoyancy_withFriction` the laminar friction makes the start smooth. In `Buoyancy_specifyFriction` a short curve with a finite slope replaces the root there.
