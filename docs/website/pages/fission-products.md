---
title: Fission products and xenon
class: TRANSFORM.Nuclear.ReactorKinetics.Reactivity.FissionProducts
kind: component
summary: This model calculates the amounts of fission products such as xenon-135 in fuel that stays in place, and the reactivity they take. It needs the fission power, the fuel volume and its fission cross-section. The page also covers the data records and two helpers for substances that a fluid carries.
limit: All fuel has one neutron flux and one set of cross-sections. Give `V_start` and `SigmaF_start` of your fuel; their defaults belong to no reactor. A warning comes only if the flux is above 10²⁰ 1/(m²·s) at the start.
scope:
  code: Iodine and xenon over time, start values, absorbers, decay heat
  calculation: No refinement of the time step recorded
  validation: Decay heat of the lumped record only
none:
  calculation: No refinement of the time step has been recorded. Nothing is divided in space, so only the error in time is left. Repeat the run with a tenfold smaller solver tolerance and compare the amounts.
checks:
- kind: code
  what: "Atoms of I-135 and Xe-135 at steady power, after a fall to half power and after shutdown"
  reference: Exact solution, matrix exponential of the decay chain
  test: TRANSFORMTest.Nuclear.ReactorKinetics.Xenon_PowerChange
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: reactor-kinetics
- kind: code
  what: "The same: reactivity of Xe-135"
  reference: The same exact solution
  test: TRANSFORMTest.Nuclear.ReactorKinetics.Xenon_PowerChange
  vars: ["unitTests.x[3]"]
  page: reactor-kinetics
- kind: code
  what: "Default start: a product that decays, and one that only absorbs neutrons"
  reference: Production equals loss, by hand
  test: TRANSFORMTest.Nuclear.ReactorKinetics.FissionProducts_DefaultStart
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: reactor-kinetics
- kind: code
  what: "Start with `use_history` after two years with 91 products: all atoms, Xe-135, Cs-137 and Sm-149, and 100 days more at the same power"
  reference: Exact solution of each decay chain
  test: TRANSFORMTest.Nuclear.ReactorKinetics.FissionProducts_PowerHistory
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  page: reactor-kinetics
- kind: code
  what: "Xe-135 and the change of reactivity after a pause of 10 hours given with `use_history`"
  reference: The same balances, integrated along the history
  test: TRANSFORMTest.Nuclear.ReactorKinetics.FissionProducts_PowerHistory
  vars: ["unitTests.x[12]", "unitTests.x[13]"]
  page: reactor-kinetics
- kind: code
  what: "`Initial_FissionProducts` for twelve products in a row, three of which also absorb neutrons"
  reference: Production equals loss, by hand
  test: TRANSFORMTest.Nuclear.ReactorKinetics.FissionProducts_LongChain
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: reactor-kinetics
- kind: code
  what: "The same function for two products that decay into each other, up to 92 % of the second one back"
  reference: "Balance of the two products, by hand"
  test: TRANSFORMTest.Nuclear.ReactorKinetics.EquilibriumAmounts_Loop
  result: "Agrees within 10⁻⁶"
  page: reactor-kinetics
- kind: code
  what: "Xe-135 and Xe-135m of `fissionProducts_cut6_U235_Pu239` at steady power and after shutdown, for thermal fission of U-235 and of Pu-239 and for fast fission of a mixture"
  reference: Cumulative yields and the exact solution of the chain
  test: TRANSFORMTest.Nuclear.ReactorKinetics.Xenon_CumulativeYield
  vars: ["unitTests.x[1]", "unitTests.x[3]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]"]
  page: reactor-kinetics
- kind: code
  what: "Xe-135, Sm-149, Kr-85 and Cs-133 of `fissionProducts_91_U235_Pu239` in fresh fuel, over 20 days at steady power and after shutdown, thermal fission of U-235"
  reference: Exact solution of each decay chain, with cumulative yields and evaluated decay data
  test: TRANSFORMTest.Nuclear.ReactorKinetics.FissionProducts_SingleProducts
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  page: reactor-kinetics
- kind: code
  what: "The same: Xe-135 and Sm-149 for fast fission of Pu-239"
  reference: The same exact solution
  test: TRANSFORMTest.Nuclear.ReactorKinetics.FissionProducts_SingleProducts
  vars: ["unitTests.x[5]", "unitTests.x[6]"]
  page: reactor-kinetics
- kind: code
  what: "Decay heat of `fissionProducts_cut6_U235_Pu239` at 0, 10⁴, 10⁵ and 10⁶ s after long operation, thermal fission of U-235 and Pu-239"
  reference: "Standard ANSI/ANS-5.1-1979, with the parameters in [LA7452]"
  test: TRANSFORMTest.Nuclear.ReactorKinetics.DecayHeat_LumpedGroups
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: reactor-kinetics
- kind: code
  what: "The same 10⁴, 10⁵ and 10⁶ s after a short pulse of fissions"
  reference: The same standard
  test: TRANSFORMTest.Nuclear.ReactorKinetics.DecayHeat_LumpedGroups
  vars: ["unitTests.x[5]", "unitTests.x[6]"]
  page: reactor-kinetics
- kind: code
  what: "The same four cases at 1, 10, 100 and 1000 s: largest deviation"
  reference: The same standard
  test: TRANSFORMTest.Nuclear.ReactorKinetics.DecayHeat_LumpedGroups
  vars: ["unitTests.x[7]"]
  scale: 100
  unit: "% of the heat"
  page: reactor-kinetics
- kind: code
  what: "Near and far decay heat in `FissionProducts_withDecayHeat`, over 40 s at changing power"
  reference: The same balances, integrated outside Modelica
  test: TRANSFORMTest.Nuclear.ReactorKinetics.PointKinetics_SparseAndDense
  vars: ["unitTests.x[8]", "unitTests.x[9]"]
  page: reactor-kinetics
- kind: code
  what: "Two absorbers beside the fuel: reactivity and atoms lost"
  reference: One flux for fuel and absorber, by hand
  test: TRANSFORMTest.Nuclear.ReactorKinetics.CoolantAbsorber_FuelVolume
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  page: reactor-kinetics
- kind: code
  what: "`TraceSubstances`: flux, atoms lost and reactivity of two absorbers in two volumes"
  reference: By hand
  test: TRANSFORMTest.Nuclear.ReactorKinetics.TraceSubstances_Absorption
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]"]
  page: reactor-kinetics
- kind: code
  what: "Half-lives of H-3 and Te-135 in `fissionProducts_H3TeIXe_U235`"
  reference: ENSDF, evaluated nuclear structure data
  test: TRANSFORMTest.Nuclear.ReactorKinetics.DataRecords_Sources
  vars: ["unitTests.x[5]", "unitTests.x[6]"]
  page: reactor-kinetics
- kind: code
  what: "Half-lives of I-135 and Xe-135 in the same record"
  reference: ENSDF, evaluated nuclear structure data
  test: TRANSFORMTest.Nuclear.ReactorKinetics.DataRecords_Sources
  vars: ["unitTests.x[7]", "unitTests.x[8]"]
  page: reactor-kinetics
- kind: code
  what: "Energy of the electrons and of the gamma rays per decay of Te-135, I-135 and Xe-135 in the same record"
  reference: Evaluated nuclear data [ENDF]
  test: TRANSFORMTest.Nuclear.ReactorKinetics.DataRecords_Sources
  vars: ["unitTests.x[12]", "unitTests.x[13]", "unitTests.x[14]", "unitTests.x[16]", "unitTests.x[17]", "unitTests.x[18]"]
  page: reactor-kinetics
- kind: validation
  what: "Decay heat of `fissionProducts_cut6_U235_Pu239` after 20 000 s of operation"
  reference: Calorimeter measurements for U-235 and Pu-239 [LA7452]
  test: TRANSFORMTest.Nuclear.ReactorKinetics.DecayHeat_LumpedGroups
  result: "Within about 7 % up to 40 000 s after the end of the fissions, for U-235 from 10 s and for Pu-239 from 20 s. 7 to 9 % too low near 100 000 s."
  page: reactor-kinetics
not_covered: |
  - Xenon in a reactor after a change of power, against a measurement.
  - The yields and cross-sections of `fissionProducts_TeIXe_U235` and `fissionProducts_H3TeIXe_U235`. They come from a textbook and have not been compared with evaluated data.
  - Amounts of the products in `fissionProducts_91_U235_Pu239`, against an analysis of used fuel.
  - A fission cross-section, yield or decay constant that changes during the run.
references:
- {key: Stacey2007, text: "W. M. Stacey. *Nuclear Reactor Physics*, 2nd edition. Wiley-VCH, 2007. Chapter 6. [doi:10.1002/9783527611041](https://doi.org/10.1002/9783527611041)"}
- {key: ENDF, text: "D. A. Brown and others. *ENDF/B-VIII.0: The 8th Major Release of the Nuclear Reaction Data Library.* Nuclear Data Sheets 148, 1, 2018."}
- {key: LA7452, text: "J. L. Yarnell, P. J. Bendt. *Calorimetric Fission Product Decay Heat Measurements for 239Pu, 233U, and 235U.* LA-7452-MS (NUREG/CR-0349), Los Alamos Scientific Laboratory, 1978."}
---
## Choosing

| Case | Class |
| --- | --- |
| Xenon and other products in fuel that stays in place | `FissionProducts`. The [point kinetics](../PointKinetics_L1_powerBased.html) contain it. |
| The same, with the decay heat of the products | `FissionProducts_withDecayHeat` |
| Products in fuel that flows | [`FissionProducts_externalBalance_withTritium`](FissionProducts_externalBalance_withTritium.html) |
| Boron or another absorber in a fluid | `TraceSubstances` |
| Names, decay constants and decay chains of all substances in a fluid, in one order | `summary_traceSubstances` |
| Amounts at equilibrium or after a power history, to calculate a start value | The function `Initial_FissionProducts` |

Choose one of these records as `Data`:

| Record | Content | For |
| --- | --- | --- |
| `fissionProducts_TeIXe_U235` | Te-135, I-135, Xe-135 | Xenon with thermal fission of U-235 |
| `fissionProducts_H3TeIXe_U235` | The same and tritium | Tritium in a molten salt |
| `fissionProducts_cut6_U235_Pu239` | H-3, I-135, Xe-135, Xe-135m and 21 lumped groups of U-235 and Pu-239 | Decay heat. In flowing fuel also gases and noble metals that you remove |
| `fissionProducts_91_U235_Pu239` | 91 single products with their decay chains | Amounts of single long-lived products, xenon and samarium. Read its [limits](#assumptions-and-limits) first. |
| `fissionProducts_0` | None | Default |
| `fissionProducts_test` | Invented values | Tests only |

`summary_traceSubstances` also takes a record of corrosion products: `corrosionProduct_1_Cr` holds dissolved chromium, `corrosionProduct_0` nothing.

## Equations

### Amounts

The fission power $Q$ gives the fission rate $F$ and the neutron flux $\phi$ in the fuel volume $V$:

$$F = \frac{Q}{w_f}, \qquad \phi = \frac{F}{\Sigma_f V}$$

$w_f$ (`w_f_start`) is the energy per fission and $\Sigma_f$ (`SigmaF_start`) the macroscopic fission cross-section of the fuel. The number of atoms $N_j$ (`mCs`) of the product $j$ follows from fission, the decay of parents, its own decay and absorption:

$$\frac{d N_j}{d t} = \gamma_j F + \sum_k a_{jk} \lambda_k N_k - (\lambda_j + \sigma_j \phi)\, N_j$$

$\lambda$ are the decay constants, $\sigma$ the absorption cross-sections and $a_{jk}$ (`parents`) the atoms of $j$ made by one decay of $k$. $\gamma_j$ is the yield, the atoms per fission. It is averaged over the fissile isotopes with `fissionSources_start` and over thermal and fast fission with `fissionTypes_start`.

### Reactivity

$$\rho_j = -\frac{\sigma_j N_j}{\bar\nu\, \Sigma_f V}$$

This is the absorption relative to the neutrons made by fission, with $\bar\nu$ (`nu_bar_start`) neutrons per fission. Absorbers from another source, such as boron in the coolant (`mCs_add`), get the flux of the fuel and the same formula with the volume of the fuel.

### Equilibrium

After long operation at constant power, production equals loss. For xenon with `fissionProducts_TeIXe_U235` [Stacey2007]:

$$N_{Xe} = \frac{(\gamma_{Te} + \gamma_{Xe}) F}{\lambda_{Xe} + \sigma_{Xe} \phi}$$

`Initial_FissionProducts` solves these balances for any decay chain. Its result is the default start value.

### Power history

Stable products reach their equilibrium only after centuries, and after a change of power xenon needs days. With `use_history = true`, the start values are the amounts that the fission power in `history` has made, beginning with fresh fuel. At constant power the equation of the [amounts](#amounts) is linear, and the matrix $A$ of its coefficients gives the solution after the time $t$:

$$N(t) = e^{A t} N(0) + \int_0^t e^{A \tau} d\tau\; \gamma F$$

### Decay heat

$$Q_{near} = \sum_j w_{near,j} \lambda_j N_j, \qquad Q_{far} = \sum_j w_{far,j} \lambda_j N_j$$

The near part is the energy of the electrons, which stays in the fuel. The far part is that of the gamma rays.

## Assumptions and limits

- **One flux.** `SigmaF_start` and the absorption cross-sections must belong to the same spectrum of neutrons. The cross-section of Xe-135 in the records, 2.6 million barn (2.65 million in the two long records), is for thermal neutrons.
- **Absorption ends a product.** The nucleus that forms when a product absorbs a neutron is not made. Cs-134 from Cs-133 is therefore missing.
- **No Xe-135m in the two short records.** In reality 16.5 % of the I-135 decays through it. At steady power the amount of Xe-135 is right, but 527 keV for each such decay are missing, 429 keV of them gamma rays.
- **Products without a loss** have no equilibrium: those that neither decay nor absorb, and at zero power all stable ones. They start from 0; for used fuel or a restart set `use_history`, or give their atoms in `mCs_start`. `SteadyStateInitial` cannot start with such a product, and both long records have some.
- **`fissionProducts_cut6_U235_Pu239`** gives the whole decay heat after thermal fission within 9 % of the standard from 1 s to 100 000 s after shutdown, and within about 15 % up to 1 000 000 s. Do not use it for later times. The heat of a single kind of element is less certain: at single times it can be 40 % off and more, for the gases up to a factor of 3.
- **`fissionProducts_91_U235_Pu239`** is for the amounts of single products:
  - Most of the short-lived products are not in it. For thermal fission of U-235 it gives 7 % of the decay heat at the end of a year of operation, 74 % one day later, about 83 % from 5 to 100 days and 97 % after a year; for Pu-239 a little more. Use `fissionProducts_cut6_U235_Pu239` for the first ten days.
  - The default start, the equilibrium, holds far too much of the stable products, which reach it only after centuries. For fresh fuel set `mCs_start = zeros(nC)` and `traceDynamics = FixedInitial`. For used fuel set `use_history`, or enter its amounts in `mCs_start`.
  - Products that form mostly by absorption, such as Cs-134, Pm-148 and Eu-154, are far too low.

## Use

### Fuel data

- Only the product $\Sigma_f V$ counts for flux and reactivity. It is the number of fissile atoms times their microscopic fission cross-section.
- In `FissionProducts` alone, set `V_start` and leave `V` at its default, which follows it. Set `Q_fission_start` to the power at the start: the default start values use both. In the point kinetics set `V`; `V_start` follows.
- With the two long records, set `fissionSources_start` and `fissionTypes_start`. By default the fissions are split evenly between U-235 and Pu-239 and between thermal and fast. For thermal fission of U-235 enter `{1,0}` and `{{1,0},{1,0}}`. The shares must add up to 1; a warning says when they do not.
- `fissionTypes_start` selects yields only. The absorption cross-sections stay those for thermal neutrons. For a fast reactor, extend the record with `sigmasA = sigmasA_f`, averages over the spectrum of a fast power reactor.

### Xenon after a change of power

{{figure xenon-power-change | Xe-135 after long operation at full power and a sudden change at time 0, with `fissionProducts_TeIXe_U235` and 2.4 neutrons per fission. The figure uses the exact solution of the equations.}}

While the power is lower, fewer neutrons remove xenon, but the iodine made before still decays to it. The peak grows with the flux.

### Start

- With `traceDynamics = FixedInitial` the run begins with `mCs_start`, by default the equilibrium at `Q_fission_start`.
- For fuel whose past is known, set `use_history = true` and list time in s and fission power in W in `history`, from the fresh fuel to the start of the run. Two years at 3 GW are `[0, 3e9; 2*365*86400, 3e9]`. Give a step as two rows with the same time. In the kinetics and the core models one history sets the precursors, the decay heat and the fission products.
- The history needs `FixedInitial`. With a steady start the products begin at equilibrium, and a warning says so.
- The point kinetics count reactivity from the start, so the history does not change the reactivity there, only its course afterwards.
- For fresh fuel set `mCs_start` to zeros.

### Heat from the decay

- `FissionProducts_withDecayHeat` only calculates the heat. Add `Qs_near` and `Qs_far` to the parts of your model that absorb it.
- Leave the decay heat out of `w_f_start`. With `fissionProducts_cut6_U235_Pu239` it is 13.2 MeV per thermal fission of U-235 and 10.9 MeV for Pu-239.

### Absorbers in a fluid

`TraceSubstances` gives the reactivity in every fluid volume and the atoms lost per second. Add this source, `mC_gens`, to the volumes. Give the atoms in `mCs` and the cross-sections in `sigmasA_start`; both are zero by default. `Vs` is the volume to which `SigmaF_start` belongs: beside solid fuel, that of the fuel. `rhos` of a volume is the reactivity of a core that is everywhere like it. Weight it with the share of the volume in the fission power before you add the volumes.

### Your own data

Extend `PartialFissionProduct`. Give a direct yield to a product whose parent is also in the record. A cumulative yield already contains the decay of the parents, and the product would be counted twice.

## Example

A reactor of 3000 MW falls to half power after one hour. Copy the model into a new file and run it.

{{code fission-products.mo}}

At full power the flux is 3.12·10¹⁷ 1/(m²·s), and xenon takes 2115 pcm of reactivity. The most, 2705 pcm, is reached 5.4 h after the change. At the end of the run it is 1754 pcm. By hand for the start: $-\frac{0.064}{2.4} \cdot \frac{8.11}{8.11 + 2.12} = -0.0211$, with $\sigma \phi$ and $\lambda$ of xenon in units of 10⁻⁵ 1/s.

## Implementation

- **Scaling.** The states are the amounts divided by `mC_nominal`. This changes no result.
- **Search for the equilibrium.** `Initial_FissionProducts` goes through the list until nothing changes. The products may stand in any order, and may form a loop. If the search does not end, a warning comes and the amounts are not those at equilibrium.
- **Power history.** Matrix exponentials give all products at once. For steps and constant power the result is exact; with 91 products the error is below 10⁻⁹ after two years. A ramp is divided into 16 steps of two parts, each with its own constant absorption, by a fourth-order Magnus method. In seven hard cases with 91 products and ramps from hours to two years, up to a flux of 6·10¹⁷ 1/(m²·s), the largest error was 0.04 % for Xe-135, 0.7 % for Cs-135 and about 0.1 % for all others.
- **Long records.** Each ramp takes up to a second at the start with 91 products, constant power about thirty times less. Give a long record of daily values as steps, two rows with the same time, not as ramps.
- **Limits of the history.** The cross-sections, yields and shares of the fissile sources are those of the start for the whole history.
