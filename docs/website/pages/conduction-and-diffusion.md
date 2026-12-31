---
title: Heat conduction and diffusion of substances in a solid
class: TRANSFORM.HeatAndMassTransfer.DiscretizedModels.HMTransfer_1D
kind: component
summary: These models are the heat conduction models with trace substances added. In each volume of the solid they calculate the temperature and the concentration of each substance, which diffuses by Fick's law. Use them for tritium or hydrogen that passes through walls.
limit: The default diffusion coefficient is practically zero, so next to nothing diffuses and no message appears. Choose a `DiffusionCoeff` model and give its data.
scope:
  code: Steady and fading profiles, sources, changing size
  calculation: Plane wall of 40 layers
  validation: Deuterium through palladium, uptake data fitted
adverse:
  validation: With literature data for the uptake at the surface, the flow is 3 to 90 times too high.
checks:
- kind: code
  what: "Concentrations in steady plane walls of 4 layers, 1-D, 2-D and 3-D"
  reference: Straight line between the concentrations at the faces
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.SteadyTrace_Balances
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  unit: mol/m³
  page: steady-trace-balances
- kind: code
  what: "Flow and concentration of two substances in a plane wall of 5 unequal layers between 600 K and 700 to 1000 K, coefficients that rise with temperature, 1-D"
  reference: The steps between the layers in series, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.BackwardDifference_VaryingDiffusion
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  page: conduction-closures
- kind: code
  what: "Concentrations of two substances whose profile fades along an insulated arc of 16 volumes, 1-D"
  reference: Exact solution on the same volumes
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.BackwardDifference_HeatAndMass
  vars: ["unitTests.x[4]", "unitTests.x[5]"]
  page: conduction-closures
- kind: code
  what: "Steady flow along the radius and concentrations along the axis and around it, `ParabolicFluxMass`, 2-D and 3-D"
  reference: Exact solutions
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.ParabolicFluxMass_2D3D
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]"]
  page: conduction-closures
- kind: code
  what: "Solids with even sources and start values for dimension 1 only: concentration of one volume in 2-D, mean temperature and mean concentration in 3-D"
  reference: Mean of the given values and a constant rate, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.StartValues_OneDirection
  vars: ["unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]"]
  page: conduction-closures
- kind: code
  what: "Concentration in a closed cylinder whose radius grows and shrinks, 1-D"
  reference: "Amount over volume, by hand"
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.FixedMass_ChangingSize
  vars: ["unitTests.x[4]"]
  page: wall-heat-storage
- kind: calculation
  what: "Flow of the same two substances through the wall divided into 40 equal layers"
  reference: Exact flow through a wall whose coefficient varies
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.BackwardDifference_VaryingDiffusion
  vars: ["unitTests.x[5]", "unitTests.x[6]"]
  note: With the 5 unequal layers the flow is up to 3.8 % above the exact one.
  page: conduction-closures
- kind: validation
  what: "Deuterium gas that passes each m² of palladium foil, 50 µm at 825 K and 25 µm at 825 and 865 K, 0.00024 to 0.12 Pa, 24 points, 5 layers, 1-D"
  reference: Measured flow [Kizu2001]
  test: TRANSFORMTest.Experiments.PalladiumMembrane_Deuterium
  vars: ["thick_825.J_fitted", "thin_825.J_fitted", "thin_865.J_fitted"]
  note: "The law for the uptake at the surface was fitted to this experiment by others, so this is no prediction. Up to 3.4 Pa the flow is up to 2.1 times too high."
  page: experiments/deuterium-palladium
not_covered: |
  - The time a substance needs to pass a wall, against a measurement.
  - The coefficients in the tables of the `DiffusionCoeff` models against their sources.
  - Heat and substances with a source of substances that depends on the concentration, such as decay.
references:
- {key: Kizu2001, text: "K. Kizu, A. Pisarev, T. Tanabe. *Co-permeation of deuterium and hydrogen through Pd.* Journal of Nuclear Materials 289, 2001, pp. 291-302."}
---
## Choosing

| Case | Class |
| --- | --- |
| Heat and substances flow along one dimension: through a wall, along a radius | `HMTransfer_1D` |
| Two dimensions, such as radius and length of a tube wall | `HMTransfer_2D` |
| Three dimensions | `HMTransfer_3D` |

Without trace substances use [heat conduction in a solid](Conduction_1D.html). The heat part of both is the same, with the same geometry, start values, sources and exposed states. That page explains them; this page adds the substances. For a wall around a fluid with substances there is `GenericPipe_wWall_wTraceMass` on the page of the [pipe with walls](../../Fluid/Pipes/GenericPipe_withWall.html).

## Equations

Volume $i$ holds the amount $n = C\, V$ of each substance, with the concentration $C$ in moles for each cubic meter of the solid:

$$\frac{dn_i}{dt} = \sum J + \frac{J_{gen,i} + J_{ext,i}}{N}$$

$\sum J$ is the flow from the neighbors and the ports in mol/s, for one solid. $J_{gen}$ is the source in the volume and $J_{ext}$ the flow that enters at `portM_external` (1-D and 2-D only), both for all $N$ (`nParallel`) solids together. Between the volumes $i$ and $i+1$, with the default `ForwardDifferenceMass_1O`:

$$J = \frac{D_i + D_{i+1}}{2}\, A\, \frac{C_i - C_{i+1}}{l}$$

$D$ is the diffusion coefficient at the temperature of the volume, $A$ the area of the face between the volumes and $l$ the distance between their nodes.

## Assumptions and limits

- **Trace amounts.** The substances do not change the density, the heat capacity or the conductivity, and carry no energy.
- **Fick's law only.** Temperature acts on $D$, but a temperature difference alone moves nothing. Traps in the metal are not calculated.
- **No decay.** Give it as a negative source: `GenericMassGeneration` as `InternalMassModel` with `n_gens = -k*wall.nCs`, where `k` is the decay constant in 1/s and `wall` the name of the component. With parallel solids multiply by their number.
- **Moving material** (`velocity_1`) carries its heat, but not the substances.
- **One solid.** The ports have the concentration in the solid. At a surface to a fluid or a gas the concentration jumps: connect `Resistances.Mass.SolubilityInterface` there and set its coefficients. With its defaults, or without it, the solid gets the concentration of the fluid.

## Use

### Diffusion coefficient

| `DiffusionCoeff` | You give |
| --- | --- |
| `GenericCoefficient` (default) | `D_ab0` in m²/s. The default is 2·10⁻¹⁶, practically zero |
| `ArrheniusEquation` | A row of its table in `iTable`, one number for each substance, or own values with `use_RecordData = false` |
| `PowerLawTemperature` | Own values `D_ab0` and `n`. The default is 0, which gives a warning. Its table has one row, used with `use_RecordData = true` |

With `use_RecordData = true` (default) `ArrheniusEquation` takes row 1 for every substance: tritium in LiF-BeF2, a molten salt. For hydrogen in stainless steel 316 set `iTable = {3}`. The help page lists all rows. Nothing checks the temperature range of the data.

### Number of volumes

{{figure diffusion-breakthrough | Hydrogen starts to diffuse through 2 mm of stainless steel. Outflow over time in minutes, in % of its final value.}}

After a step of the concentration, the exact time lag of a plane wall of the thickness $L$ is $L^2/(6D)$. With one or two volumes the outflow starts too early and then rises too slowly. The final flow through a plane wall with constant $D$ and no source is exact with any number of volumes. For a tube or a heated wall, use more volumes or `ParabolicFluxMass`, repeat the run with twice the volumes and compare.

### Start and connections

- Set `nC`, the number of substances. The start concentration is 0 by default. Set `C_a1_start`, and `C_b1_start` if the other face differs. The sides of dimensions 2 and 3 take the mean of the two, and a volume where sides meet takes the mean of these sides. For another profile give all values in `Cs_start`.
- `traceDynamics` follows `energyDynamics`.
- A fixed concentration at a port with an exposed state gives that state two start values. With `FixedInitial` the run does not start. Set `exposeState` of that port to false. It counts for heat and substances alike.
- `portM_a1` and `portM_b1` carry the substances, `port_a1` and `port_b1` the heat. An open port passes nothing.
- `adiabaticDims` stops only the heat along a dimension. `adiabaticDimsMT` does the same for the substances.

## Example

Hydrogen at 1 mol/m³ on one face of a steel wall of 2 mm and 1 m² at 600 °C. The other face is kept free of it. Copy the model into a new file and run it.

{{code conduction-and-diffusion.mo}}

After 10 000 s, 4.367·10⁻⁷ mol/s leave the wall. By hand: $D$ = 8.734·10⁻¹⁰ m²/s from row 3 of the table, and $D A C / L$ = 4.367·10⁻⁷ mol/s. The time lag is 763 s.

## Implementation

- **Small numbers.** Amounts in a wall are often tiny, and a solver may take them for zero. `use_nCs_scaled = true` makes the amount over `C_nominal` the state; set `C_nominal` to the size of the concentration you expect.
- **`ParabolicFluxMass`** takes the concentration of a volume as its average. Use it with at least 3 volumes, no exposed state and a wall that keeps its shape.
