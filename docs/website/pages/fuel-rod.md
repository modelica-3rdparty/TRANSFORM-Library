---
title: Fuel rod with one to three layers
class: TRANSFORM.Nuclear.FuelModels.Regions_3_FD2DCyl
kind: component
summary: These models calculate the temperatures in a cylindrical fuel rod along its radius and its length. The rod has up to three layers, such as fuel, gap and cladding. Heat is made in the innermost layer and leaves through the outer surface.
limit: The gap keeps its size and only conducts. Thermal expansion, contact, radiation and burnup change the resistance of a real gap by much, and you have to put them into its material.
scope:
  code: Heat flow and temperature rise, solid and hollow pellets
  calculation: No refinement recorded for these models
  validation: No measurement compared yet
none:
  calculation: No refinement has been recorded for the fuel rod. The page of the [finite difference cylinder](../../HeatAndMassTransfer/DiscretizedModels/ClassicalMethod/Cylinder_FD.html) has a check with 20 nodes and a conductivity that varies, for a method that places the nodes along the axis differently. For your case, repeat the run with twice the nodes `nR_1`.
  validation: No measurement of a fuel rod has been compared yet. Compare the temperature at the center with data for your fuel and your gap.
checks:
- kind: code
  what: "Temperature rise from the surface to the inner wall: hollow pellet alone, and hollow pellet with gap and cladding, 15 nodes in the pellet"
  reference: Exact solution for a constant conductivity
  test: TRANSFORMTest.Nuclear.FuelModels.FuelPellet_HollowAndUnequal
  vars: ["unitTests.x[2]", "unitTests.x[7]"]
  page: reactor-kinetics
- kind: code
  what: "Heat flow from three parallel rods with one, two and three layers, volumes of equal and of unequal height"
  reference: Power given to the rods
  test: TRANSFORMTest.Nuclear.FuelModels.FuelPellet_HollowAndUnequal
  vars: ["unitTests.x[1]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  page: reactor-kinetics
not_covered: |
  - Measurements of a fuel rod.
  - The temperature inside a solid pellet and in `Regions_2_FD2DCyl`, against a reference.
  - Temperatures during a transient, against a reference.
references:
- {key: Popov2000, text: "S. G. Popov, J. J. Carbajo, V. K. Ivanov, G. L. Yoder. *Thermophysical Properties of MOX and UO2 Fuels Including the Effects of Irradiation.* ORNL/TM-2000/351, 2000."}
---
## Choosing

| Rod | Class |
| --- | --- |
| Fuel, gap and cladding | `Regions_3_FD2DCyl` |
| Fuel and cladding, without a gap | `Regions_2_FD2DCyl` |
| Bare fuel, or an electric heater of one material | `Regions_1_FD2DCyl` |
| Fuel rods with coolant and reactor kinetics in one component | `Regions_1`, `Regions_2` and `Regions_3` of the [core channel](../CoreSubchannels/Regions_3.html) |

## Equations

Each layer is a [finite difference cylinder](../../HeatAndMassTransfer/DiscretizedModels/ClassicalMethod/Cylinder_FD.html), which solves

$$\rho\, c_p \frac{\partial T}{\partial t} = \frac{1}{r} \frac{\partial}{\partial r}\Big(r \lambda \frac{\partial T}{\partial r}\Big) + \frac{\partial}{\partial z}\Big(\lambda \frac{\partial T}{\partial z}\Big) + q'''$$

with the density $\rho$ at 25 °C, the heat capacity $c_p$ and the conductivity $\lambda$ of its material. The heat source $q'''$ is zero outside the fuel. In the volume $i$ of the height $\Delta z_i$ it is

$$q'''_i = \frac{P_i}{n\, \pi (r_o^2 - r_i^2)\, \Delta z_i}$$

$P_i$ (`Power_in`) is the power of this volume of all $n$ rods (`nParallel`), and $r_i$ and $r_o$ are the inner and outer radius of the fuel.

In a steady state with constant conductivities and no heat flow along the rod, the power per length of one rod $q' = P_i/(n\, \Delta z_i)$ gives the rises

$$\Delta T_{fuel} = \frac{q'}{4 \pi \lambda}, \qquad \Delta T_{layer} = \frac{q'}{2 \pi \lambda} \ln \frac{r_2}{r_1}$$

over a solid pellet and over a gap or cladding with the radii $r_1$ and $r_2$.

{{figure rod-profile | Rod with a pellet of 8.2 mm diameter and a cladding of 0.57 mm, 610 K outside. Conductivities 3, 0.3 and 18 W/(m·K) for pellet, gap and cladding, and no heat flow along the rod. Circles are the nodes of the pellet.}}

## Assumptions and limits

- **Layers touch.** Two neighbors have the same temperature where they meet. A gap or a contact resistance needs a layer of its own.
- **Fixed size.** The radii do not follow the temperature, so the gap does not close at high power.
- **Even heat over the radius.** The lower power inside a thick or burnt pellet is not calculated.
- **No heat through the ends** or the wall of a central hole.
- **No melting.** Above the melting point, 3120 K for uranium dioxide [Popov2000], the run goes on with a warning, and the properties are extrapolated.
- **Symmetry.** The temperature is the same all around the rod.

## Use

- **Power:** `Power_in[i]` is the power in W of the axial volume `i`, not a power per length, and for all `nParallel` rods together. The [power profile](../PowerProfiles/GenericPowerProfile.html) splits a total power.
- **Outer surface:** connect `heatPorts_b` to `heatPorts[:,1]` of a [pipe](../../Fluid/Pipes/GenericPipe_MultiTransferSurface.html) with `use_HeatTransfer = true`, a chosen `HeatTransfer` and the same number of volumes, or to a boundary condition. The heat flow there is that of all `nParallel` rods.
- **Order:** volume 1 is the lowest.
- **Nodes:** `nR_1`, `nR_2` and `nR_3` nodes along the radius, both surfaces included. They and `nZ` are at least 2. The average of the pellet needs more nodes than the temperature at the center. In a steady state with a constant conductivity, the average rise of a solid pellet above the surface is too low by 12.5 % with 3 nodes, the default, and by 1 % with 8.
- **Gap:** choose a gas such as `TRANSFORM.Media.Solids.Helium`, or a material of your own with the conductivity that gives the resistance you want. A thin gap of the width $\delta$ and the conductance $h$ in W/(m²·K) has $\lambda = h\, \delta$.
- **Hollow pellet:** set `r_1_inner` above 0.
- **Volumes of unequal height:** give their centers in `zs`, the first at half its height. The heights must add up to `length`.
- **Start:** the start temperatures are 20 °C unless you set `T_start_1` to `T_start_3`. With `energyDynamics = FixedInitial` they are imposed; with the default they are only a proposal to the tool. The border between two layers takes the start temperature of the inner one. For a steady start set `energyDynamics = SteadyStateInitial`.
- **Results:** `region_1.solutionMethod.T_effective` is the average fuel temperature, `T_max` beside it the highest one, and `Ts[k,i]` the temperature of the node `k` from the center in the volume `i`.

## Example

A rod of a water reactor with 70 kW, 3.7 m long, has a surface of 610 K. At 10 s its power falls to 5 %. Copy the model into a new file and run it.

{{code fuel-rod.mo}}

In the second volume, with 25 kW/m, the center starts at 1564 K and the surface of the pellet at 891 K: the gap takes 257 K, the cladding 24 K. The average of the fuel over all four volumes is 1044 K. At the end the center is at 646 K. A separate integration of the conductivities over the radius gives 1565 K, 891 K, 1046 K and 646 K.
